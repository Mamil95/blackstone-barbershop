package com.blackstone.barbershop.services;

import com.blackstone.barbershop.dto.EtaResponse;
import com.blackstone.barbershop.dto.LocationPingRequest;
import com.blackstone.barbershop.models.Barber;
import com.blackstone.barbershop.models.BarberLocationLog;
import com.blackstone.barbershop.models.Order;
import com.blackstone.barbershop.repositories.BarberLocationLogRepository;
import com.blackstone.barbershop.repositories.BarberRepository;
import com.blackstone.barbershop.repositories.OrderRepository;
import com.blackstone.barbershop.security.AuthenticatedUser;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDateTime;
import java.util.Objects;
import java.util.concurrent.ConcurrentHashMap;

@Service
@RequiredArgsConstructor
@Slf4j
public class TrackingService {

    private final OrderRepository orderRepository;
    private final BarberRepository barberRepository;
    private final BarberLocationLogRepository locationLogRepository;
    private final PushNotificationService pushNotificationService;
    private final ConcurrentHashMap<Long, EtaResponse> latestEtaCache = new ConcurrentHashMap<>();

    private static final double EARTH_RADIUS_KM = 6371.0;

    /**
     * Start live navigation for an order
     */
    @Transactional
    public boolean startNavigation(Long orderId, AuthenticatedUser principal) {
        Order order = orderRepository.findById(Objects.requireNonNull(orderId))
                .orElseThrow(() -> new IllegalArgumentException("Pesanan tidak ditemukan."));
        if (!"ROLE_ADMIN".equals(principal.role())
                && (!"ROLE_BARBER".equals(principal.role())
                || !Objects.equals(order.getBarber().getUser().getId(), principal.id()))) {
            throw new org.springframework.security.access.AccessDeniedException("Akses ke pesanan ditolak.");
        }
        if (!isPaymentAllowedForTracking(order)
                || (order.getOrderStatus() != Order.OrderStatus.BARBER_ASSIGNED
                && order.getOrderStatus() != Order.OrderStatus.ON_THE_WAY)) {
            throw new IllegalArgumentException("Navigasi hanya dapat dimulai untuk pesanan yang sudah dibayar atau menggunakan COD dan ditugaskan.");
        }

        order.setOrderStatus(Order.OrderStatus.ON_THE_WAY);
        order.setNavigationStartedAt(LocalDateTime.now());
        orderRepository.save(order);

        // Push notification to Customer
        if (order.getCustomer().getFcmToken() != null) {
            pushNotificationService.sendPushNotification(
                    order.getCustomer().getFcmToken(),
                    "Barber Sedang Menuju Lokasi Anda!",
                    order.getBarber().getUser().getFullName() + " sedang dalam perjalanan ke alamat Anda.",
                    null
            );
        }
        return true;
    }

    /**
     * Record 10-second GPS ping from Barber App and dynamically calculate ETA
     */
    @Transactional
    public EtaResponse recordLocationPing(LocationPingRequest ping, AuthenticatedUser principal) {
        Order order = orderRepository.findById(Objects.requireNonNull(ping.getOrderId()))
                .orElseThrow(() -> new IllegalArgumentException("Pesanan tidak ditemukan."));
        Barber barber = barberRepository.findByUserId(principal.id())
                .orElseThrow(() -> new IllegalArgumentException("Profil barber tidak ditemukan."));
        if (!"ROLE_BARBER".equals(principal.role()) || !order.getBarber().getId().equals(barber.getId())) {
            throw new org.springframework.security.access.AccessDeniedException("Akses lokasi pesanan ditolak.");
        }
        if (!isPaymentAllowedForTracking(order)
                || order.getOrderStatus() != Order.OrderStatus.ON_THE_WAY) {
            throw new IllegalArgumentException("Lokasi hanya dapat dikirim untuk pesanan aktif yang sudah dibayar atau menggunakan COD.");
        }
        BigDecimal currentLatitude = ping.getLatitude();
        BigDecimal currentLongitude = ping.getLongitude();
        if (currentLatitude == null || currentLongitude == null
                || currentLatitude.abs().compareTo(BigDecimal.valueOf(90)) > 0
                || currentLongitude.abs().compareTo(BigDecimal.valueOf(180)) > 0) {
            throw new IllegalArgumentException("Koordinat GPS tidak valid.");
        }

        barber.setCurrentLatitude(currentLatitude);
        barber.setCurrentLongitude(currentLongitude);
        barber.setLastLocationUpdatedAt(LocalDateTime.now());
        barberRepository.save(barber);

        Double destLat = null;
        Double destLng = null;
        Double distanceKm = null;
        if (order.getDeliveryLatitude() != null && order.getDeliveryLongitude() != null) {
            double latitude = order.getDeliveryLatitude().doubleValue();
            double longitude = order.getDeliveryLongitude().doubleValue();
            destLat = latitude;
            destLng = longitude;
            distanceKm = calculateDistanceKm(
                    currentLatitude.doubleValue(), currentLongitude.doubleValue(), latitude, longitude);
        }
        Integer remainingMeters = distanceKm == null ? null : (int) (distanceKm * 1000);
        Integer estimatedMinutes = distanceKm == null ? null
                : Math.max(1, (int) Math.ceil((distanceKm / 20.0) * 60.0));
        boolean arrived = remainingMeters != null && remainingMeters <= 50;
        if (arrived && order.getOrderStatus() == Order.OrderStatus.ON_THE_WAY) {
            order.setOrderStatus(Order.OrderStatus.ARRIVED);
            order.setArrivedAt(LocalDateTime.now());
        }

        // Update Order with current distance and ETA
        if (distanceKm != null) {
            order.setTravelDistanceKm(BigDecimal.valueOf(distanceKm).setScale(2, RoundingMode.HALF_UP));
            order.setTravelDurationMinutes(estimatedMinutes);
        }
        orderRepository.save(order);

        // Record location log
        BarberLocationLog logEntry = BarberLocationLog.builder()
                .order(order)
                .barber(barber)
                .latitude(currentLatitude)
                .longitude(currentLongitude)
                .heading(ping.getHeading() != null ? ping.getHeading() : BigDecimal.ZERO)
                .speedKph(ping.getSpeedKph() != null ? ping.getSpeedKph() : BigDecimal.ZERO)
                .remainingDistanceMeters(remainingMeters)
                .estimatedTimeSeconds(estimatedMinutes == null ? null : estimatedMinutes * 60)
                .build();
        locationLogRepository.save(Objects.requireNonNull(logEntry));

        String statusText = arrived ? "Barber sudah tiba di lokasi!"
                : estimatedMinutes == null ? "Lokasi barber aktif; ETA belum tersedia untuk alamat ini."
                : "Barber sedang menuju lokasi (Estimasi " + estimatedMinutes + " Menit)";

        EtaResponse response = EtaResponse.builder()
                .orderId(order.getId())
                .currentLatitude(currentLatitude)
                .currentLongitude(currentLongitude)
                .destinationLatitude(destLat == null ? null : BigDecimal.valueOf(destLat))
                .destinationLongitude(destLng == null ? null : BigDecimal.valueOf(destLng))
                .distanceKm(distanceKm == null ? null : Math.round(distanceKm * 10.0) / 10.0)
                .remainingDistanceMeters(remainingMeters)
                .estimatedDurationMinutes(estimatedMinutes)
                .statusText(statusText)
                .isArrived(arrived)
                .build();
        latestEtaCache.put(order.getId(), response);
        return response;
    }

    /**
     * Get live tracking status for Customer tracking screen
     */
    @Transactional(readOnly = true)
    public EtaResponse getLiveTracking(Long orderId, AuthenticatedUser principal) {
        Order order = orderRepository.findWithDetailsById(Objects.requireNonNull(orderId))
                .orElseThrow(() -> new IllegalArgumentException("Pesanan tidak ditemukan."));
        boolean isCustomer = "ROLE_CUSTOMER".equals(principal.role())
                && Objects.equals(order.getCustomer().getId(), principal.id());
        boolean isBarber = "ROLE_BARBER".equals(principal.role())
                && Objects.equals(order.getBarber().getUser().getId(), principal.id());
        if (!isCustomer && !isBarber && !"ROLE_ADMIN".equals(principal.role())) {
            throw new org.springframework.security.access.AccessDeniedException("Akses tracking ditolak.");
        }

        EtaResponse cached = latestEtaCache.get(orderId);
        if (cached != null) {
            return cached;
        }

        BarberLocationLog latest = locationLogRepository.findLatestByOrderId(orderId).orElse(null);
        BigDecimal currentLat = latest == null ? null : latest.getLatitude();
        BigDecimal currentLng = latest == null ? null : latest.getLongitude();
        BigDecimal destinationLat = order.getDeliveryLatitude();
        BigDecimal destinationLng = order.getDeliveryLongitude();
        Double distanceKm = currentLat == null || currentLng == null
                || destinationLat == null || destinationLng == null ? null
                : calculateDistanceKm(currentLat.doubleValue(), currentLng.doubleValue(),
                destinationLat.doubleValue(), destinationLng.doubleValue());
        Integer remainingMeters = distanceKm == null ? null : (int) (distanceKm * 1000);
        Integer estimatedMinutes = distanceKm == null ? null
                : Math.max(1, (int) Math.ceil((distanceKm / 20.0) * 60.0));

        EtaResponse response = EtaResponse.builder()
                .orderId(order.getId())
                .currentLatitude(currentLat)
                .currentLongitude(currentLng)
                .destinationLatitude(destinationLat)
                .destinationLongitude(destinationLng)
                .distanceKm(distanceKm == null ? null : Math.round(distanceKm * 10.0) / 10.0)
                .remainingDistanceMeters(remainingMeters)
                .estimatedDurationMinutes(estimatedMinutes)
                .statusText(estimatedMinutes == null ? "Lokasi live atau titik alamat belum tersedia."
                        : "Estimasi tiba dalam " + estimatedMinutes + " menit")
                .isArrived(order.getOrderStatus() == Order.OrderStatus.ARRIVED
                        || (remainingMeters != null && remainingMeters <= 50))
                .build();
        if (latest != null) {
            latestEtaCache.put(orderId, response);
        }
        return response;
    }

    private boolean isPaymentAllowedForTracking(Order order) {
        return order.getPaymentStatus() == Order.PaymentStatus.PAID
                || (order.getPaymentMethod() == Order.PaymentMethod.CASH
                && order.getPaymentStatus() == Order.PaymentStatus.UNPAID);
    }

    private double calculateDistanceKm(double lat1, double lon1, double lat2, double lon2) {
        double latDistance = Math.toRadians(lat2 - lat1);
        double lonDistance = Math.toRadians(lon2 - lon1);
        double a = Math.sin(latDistance / 2) * Math.sin(latDistance / 2)
                + Math.cos(Math.toRadians(lat1)) * Math.cos(Math.toRadians(lat2))
                * Math.sin(lonDistance / 2) * Math.sin(lonDistance / 2);
        double c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
        return EARTH_RADIUS_KM * c;
    }
}
