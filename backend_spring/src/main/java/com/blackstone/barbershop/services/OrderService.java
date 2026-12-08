package com.blackstone.barbershop.services;

import com.blackstone.barbershop.dto.CreateOrderRequest;
import com.blackstone.barbershop.dto.OrderResponse;
import com.blackstone.barbershop.models.*;
import com.blackstone.barbershop.repositories.*;
import com.blackstone.barbershop.security.AuthenticatedUser;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Objects;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
public class OrderService {

    private final OrderRepository orderRepository;
    private final UserRepository userRepository;
    private final BarberRepository barberRepository;
    private final ServiceItemRepository serviceItemRepository;
    private final BarberScheduleService barberScheduleService;
    private final PaymentService paymentService;

    private static final BigDecimal DEFAULT_TRANSPORT_FEE = new BigDecimal("25000.00");
    private static final BigDecimal DEFAULT_PLATFORM_FEE = new BigDecimal("2000.00");

    @Transactional
    public OrderResponse createOrder(CreateOrderRequest request, AuthenticatedUser principal) {
        if (!"ROLE_CUSTOMER".equals(principal.role())) {
            throw new IllegalArgumentException("Hanya akun pelanggan yang dapat membuat pesanan.");
        }
        if (request.getBookingDate() == null || request.getBookingTime() == null
                || request.getBarberId() == null || request.getServiceIds() == null
                || request.getServiceIds().isEmpty()) {
            throw new IllegalArgumentException("Jadwal, barber, dan setidaknya satu layanan wajib dipilih.");
        }
        if (request.getBookingDate().isBefore(LocalDateTime.now().toLocalDate())) {
            throw new IllegalArgumentException("Tanggal booking tidak boleh berada di masa lalu.");
        }
        boolean homeService = "HOME_SERVICE".equalsIgnoreCase(request.getServiceType());
        boolean inStore = "IN_STORE".equalsIgnoreCase(request.getServiceType());
        if (!homeService && !inStore) {
            throw new IllegalArgumentException("Jenis layanan tidak valid.");
        }
        String paymentMethod = request.getPaymentMethod() == null
                ? "QRIS" : request.getPaymentMethod().trim().toUpperCase();
        Order.PaymentMethod resolvedPaymentMethod = resolvePaymentMethod(paymentMethod);
        boolean payOnDelivery = resolvedPaymentMethod == Order.PaymentMethod.CASH
                || resolvedPaymentMethod == Order.PaymentMethod.COD;

        User customer = userRepository.findById(Objects.requireNonNull(principal.id()))
                .filter(user -> Boolean.TRUE.equals(user.getIsActive()))
                .orElseThrow(() -> new IllegalArgumentException("Akun pelanggan tidak ditemukan atau tidak aktif."));

        Barber barber = barberRepository.findById(Objects.requireNonNull(request.getBarberId()))
                .orElseThrow(() -> new IllegalArgumentException("Barber tidak ditemukan."));
        if (!Boolean.TRUE.equals(barber.getIsOnline())
                || (homeService && !Boolean.TRUE.equals(barber.getIsHomeServiceReady()))) {
            throw new IllegalArgumentException("Barber tidak tersedia untuk booking ini.");
        }

        List<ServiceItem> selectedServices =
                serviceItemRepository.findAllById(Objects.requireNonNull(request.getServiceIds()));
        if (selectedServices.size() != request.getServiceIds().stream().distinct().count()
                || selectedServices.stream().anyMatch(service -> !Boolean.TRUE.equals(service.getIsActive())
                || (homeService && !Boolean.TRUE.equals(service.getIsHomeServiceAvailable())))) {
            throw new IllegalArgumentException("Satu atau lebih layanan tidak tersedia.");
        }
        BigDecimal subtotal = selectedServices.stream()
                .map(service -> service.getPrice())
                .reduce(BigDecimal.ZERO, (total, price) -> total.add(price));
        BigDecimal transportFee = homeService ? DEFAULT_TRANSPORT_FEE : BigDecimal.ZERO;
        BigDecimal totalAmount = subtotal.add(transportFee).add(DEFAULT_PLATFORM_FEE);

        if (homeService && (request.getDeliveryAddressTitle() == null || request.getDeliveryAddressTitle().isBlank()
                || request.getDeliveryAddressDetails() == null || request.getDeliveryAddressDetails().isBlank())) {
            throw new IllegalArgumentException("Alamat lengkap diperlukan untuk home service.");
        }
        barberScheduleService.lockSlot(barber.getId(), request.getBookingDate(), request.getBookingTime());

        String orderCode = "BS-" + UUID.randomUUID().toString().replace("-", "").substring(0, 20).toUpperCase();
        Order order = Order.builder()
                .orderCode(orderCode)
                .customer(customer)
                .barber(barber)
                .serviceType(inStore ? Order.ServiceType.IN_STORE : Order.ServiceType.HOME_SERVICE)
                .bookingDate(request.getBookingDate())
                .bookingTime(request.getBookingTime())
                .deliveryAddressTitle(request.getDeliveryAddressTitle())
                .deliveryAddressDetails(request.getDeliveryAddressDetails())
                .deliveryLatitude(request.getDeliveryLatitude())
                .deliveryLongitude(request.getDeliveryLongitude())
                .aiDetectedFaceShape(request.getAiDetectedFaceShape())
                .aiSelectedStyleName(request.getAiSelectedStyleName())
                .aiMatchPercentage(request.getAiMatchPercentage())
                .aiStyleNotes(request.getAiStyleNotes())
                .serviceSubtotal(subtotal)
                .transportFee(transportFee)
                .platformFee(DEFAULT_PLATFORM_FEE)
                .totalAmount(totalAmount)
                .orderStatus(payOnDelivery ? Order.OrderStatus.BARBER_ASSIGNED : Order.OrderStatus.PENDING_PAYMENT)
                .paymentMethod(resolvedPaymentMethod)
                .paymentStatus(Order.PaymentStatus.UNPAID)
                .build();

        for (ServiceItem s : selectedServices) {
            OrderItem item = OrderItem.builder()
                    .order(order)
                    .service(s)
                    .serviceName(s.getName())
                    .price(s.getPrice())
                    .quantity(1)
                    .isAiRecommended(s.getName().toLowerCase().contains("styling"))
                    .build();
            order.getOrderItems().add(item);
        }

        Order saved = orderRepository.save(Objects.requireNonNull(order));
        if (!payOnDelivery) {
            saved.setQrisUrl(paymentService.createSnapPayment(saved, customer));
            saved = orderRepository.save(saved);
        }
        log.info("[CREATE ORDER] Successfully created order: {} with ID: {}", saved.getOrderCode(), saved.getId());
        return mapToDto(saved);
    }

    private Order.PaymentMethod resolvePaymentMethod(String paymentMethod) {
        return switch (paymentMethod) {
            case "QRIS" -> Order.PaymentMethod.QRIS;
            case "BANK_TRANSFER_VA", "BANK_TRANSFER", "VA" -> Order.PaymentMethod.BANK_TRANSFER_VA;
            case "EWALLET", "E_WALLET", "GOPAY" -> Order.PaymentMethod.EWALLET;
            case "CASH" -> Order.PaymentMethod.CASH;
            case "COD", "BAYAR_DI_TEMPAT" -> Order.PaymentMethod.COD;
            default -> throw new IllegalArgumentException(
                    "Metode pembayaran tidak valid. Pilih QRIS, transfer bank, e-wallet, tunai, atau COD.");
        };
    }

    @Transactional
    public OrderResponse confirmCashPayment(Long orderId, AuthenticatedUser principal) {
        if (!"ROLE_BARBER".equals(principal.role())) {
            throw new org.springframework.security.access.AccessDeniedException(
                    "Hanya barber yang ditugaskan dapat mengonfirmasi pembayaran tunai.");
        }
        Barber barber = barberRepository.findByUserId(Objects.requireNonNull(principal.id()))
                .orElseThrow(() -> new IllegalArgumentException("Profil barber tidak ditemukan."));
        Order order = orderRepository.findByIdForUpdate(Objects.requireNonNull(orderId))
                .orElseThrow(() -> new IllegalArgumentException("Pesanan tidak ditemukan."));
        if (!Objects.equals(order.getBarber().getId(), barber.getId())) {
            throw new org.springframework.security.access.AccessDeniedException(
                    "Pesanan ini tidak ditugaskan kepada Anda.");
        }
        if (order.getPaymentMethod() != Order.PaymentMethod.CASH
                && order.getPaymentMethod() != Order.PaymentMethod.COD) {
            throw new IllegalArgumentException("Konfirmasi ini hanya berlaku untuk pembayaran di tempat.");
        }
        if (order.getPaymentStatus() == Order.PaymentStatus.PAID) {
            return mapToDto(order);
        }
        if (order.getPaymentStatus() != Order.PaymentStatus.UNPAID
                || order.getOrderStatus() == Order.OrderStatus.CANCELLED) {
            throw new IllegalArgumentException("Pesanan ini tidak dapat dikonfirmasi pembayarannya.");
        }

        order.setPaymentStatus(Order.PaymentStatus.PAID);
        orderRepository.save(order);
        log.info("Barber {} confirmed cash payment for order {}", barber.getId(), order.getOrderCode());
        return mapToDto(order);
    }

    @Transactional(readOnly = true)
    public OrderResponse getOrderById(Long id, AuthenticatedUser principal) {
        Order order = orderRepository.findWithDetailsById(Objects.requireNonNull(id))
                .orElseThrow(() -> new IllegalArgumentException("Pesanan tidak ditemukan."));
        boolean isCustomerOwner = "ROLE_CUSTOMER".equals(principal.role())
                && order.getCustomer().getId().equals(principal.id());
        boolean isBarberOwner = "ROLE_BARBER".equals(principal.role())
                && barberRepository.findByUserId(principal.id())
                .map(barber -> barber.getId().equals(order.getBarber().getId())).orElse(false);
        if (!isCustomerOwner && !isBarberOwner && !"ROLE_ADMIN".equals(principal.role())) {
            throw new org.springframework.security.access.AccessDeniedException("Akses ke pesanan ditolak.");
        }
        return mapToDto(order);
    }

    @Transactional(readOnly = true)
    public List<OrderResponse> getActiveOrdersForBarber(Long barberId, AuthenticatedUser principal) {
        if (!"ROLE_ADMIN".equals(principal.role())
                && (!"ROLE_BARBER".equals(principal.role())
                || barberRepository.findByUserId(principal.id())
                .map(barber -> barber.getId().equals(barberId)).orElse(false) == false)) {
            throw new org.springframework.security.access.AccessDeniedException("Akses ke pesanan barber ditolak.");
        }
        return orderRepository.findActiveOrdersForBarber(barberId).stream()
                .map(this::mapToDto)
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public List<OrderResponse> getActiveOrdersForCurrentBarber(AuthenticatedUser principal) {
        if (!"ROLE_BARBER".equals(principal.role())) {
            throw new org.springframework.security.access.AccessDeniedException(
                    "Daftar pesanan ini hanya tersedia untuk akun barber.");
        }
        Barber barber = barberRepository.findByUserId(Objects.requireNonNull(principal.id()))
                .orElseThrow(() -> new IllegalArgumentException("Profil barber tidak ditemukan."));
        return orderRepository.findActiveOrdersForBarber(barber.getId()).stream()
                .map(this::mapToDto)
                .collect(Collectors.toList());
    }

    public OrderResponse mapToDto(Order order) {
        List<OrderResponse.OrderItemDto> items = order.getOrderItems().stream()
                .map(item -> OrderResponse.OrderItemDto.builder()
                        .serviceId(item.getService().getId())
                        .serviceName(item.getServiceName())
                        .price(item.getPrice())
                        .quantity(item.getQuantity())
                        .isAiRecommended(item.getIsAiRecommended())
                        .build())
                .collect(Collectors.toList());

        return OrderResponse.builder()
                .orderId(order.getId())
                .orderCode(order.getOrderCode())
                .customerName(order.getCustomer().getFullName())
                .customerPhone(order.getCustomer().getPhoneNumber())
                .customerAvatar(order.getCustomer().getProfileImageUrl())
                .barberName(order.getBarber().getUser().getFullName())
                .barberAvatar(order.getBarber().getUser().getProfileImageUrl())
                .barberPhone(order.getBarber().getUser().getPhoneNumber())
                .serviceType(order.getServiceType().name())
                .bookingDate(order.getBookingDate())
                .bookingTime(order.getBookingTime())
                .deliveryAddressTitle(order.getDeliveryAddressTitle())
                .deliveryAddressDetails(order.getDeliveryAddressDetails())
                .deliveryLatitude(order.getDeliveryLatitude())
                .deliveryLongitude(order.getDeliveryLongitude())
                .aiDetectedFaceShape(order.getAiDetectedFaceShape())
                .aiSelectedStyleName(order.getAiSelectedStyleName())
                .aiMatchPercentage(order.getAiMatchPercentage())
                .aiStyleNotes(order.getAiStyleNotes())
                .serviceSubtotal(order.getServiceSubtotal())
                .transportFee(order.getTransportFee())
                .platformFee(order.getPlatformFee())
                .totalAmount(order.getTotalAmount())
                .orderStatus(order.getOrderStatus().name())
                .paymentMethod(order.getPaymentMethod().name())
                .paymentStatus(order.getPaymentStatus().name())
                .paymentUrl(order.getQrisUrl())
                .qrisUrl(order.getQrisUrl())
                .virtualAccountNumber(order.getVirtualAccountNumber())
                .travelDistanceKm(order.getTravelDistanceKm())
                .travelDurationMinutes(order.getTravelDurationMinutes())
                .navigationStartedAt(order.getNavigationStartedAt())
                .items(items)
                .build();
    }
}
