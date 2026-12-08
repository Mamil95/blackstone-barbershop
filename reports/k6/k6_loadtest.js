import http from 'k6/http';
import { check, group, sleep } from 'k6';
import { Trend, Rate } from 'k6/metrics';

const CORE_URL = __ENV.CORE_URL || 'http://127.0.0.1:8080';
const AI_URL = __ENV.AI_URL || 'http://127.0.0.1:5000';
const faceImg = open('./test_face.jpg', 'b');

const loginDuration = new Trend('custom_login_duration', true);
const scheduleDuration = new Trend('custom_schedule_duration', true);
const orderDuration = new Trend('custom_order_duration', true);
const trackingDuration = new Trend('custom_tracking_duration', true);
const aiScanDuration = new Trend('custom_ai_scan_duration', true);
const errorRate = new Rate('custom_error_rate');

export const options = {
  stages: [
    { duration: '5s', target: 15 },
    { duration: '15s', target: 35 },
    { duration: '15s', target: 50 },
    { duration: '5s', target: 0 },
  ],
  thresholds: {
    http_req_failed: ['rate<0.05'],
  },
};

function todayIso() {
  return new Date().toISOString().slice(0, 10);
}

export function setup() {
  const custRes = http.post(
    `${CORE_URL}/api/auth/login`,
    JSON.stringify({ phoneNumber: '+628123456789', password: 'Blackstone123', role: 'CUSTOMER' }),
    { headers: { 'Content-Type': 'application/json' } }
  );
  const barberRes = http.post(
    `${CORE_URL}/api/auth/login`,
    JSON.stringify({ phoneNumber: '+628119876543', password: 'Blackstone123', role: 'BARBER' }),
    { headers: { 'Content-Type': 'application/json' } }
  );
  const custJson = custRes.json();
  const barberJson = barberRes.json();
  if (!custJson?.data?.token || !barberJson?.data?.token) {
    throw new Error(`Setup login failed: cust=${custRes.status} ${custRes.body}, barber=${barberRes.status} ${barberRes.body}`);
  }
  return {
    customerToken: custJson.data.token,
    barberToken: barberJson.data.token,
    targetDate: todayIso(),
  };
}

export default function (data) {
  const custHeaders = {
    Authorization: `Bearer ${data.customerToken}`,
    'Accept-Encoding': 'gzip',
  };
  const barberHeaders = {
    Authorization: `Bearer ${data.barberToken}`,
    'Content-Type': 'application/json',
    'Accept-Encoding': 'gzip',
  };

  // 1. Auth Login (15% of iterations to avoid saturating 100% CPU on BCrypt alone while still measuring login latency)
  if (__ITER % 6 === 0) {
    group('auth_login', () => {
      const res = http.post(
        `${CORE_URL}/api/auth/login`,
        JSON.stringify({ phoneNumber: '08123456789', password: 'Blackstone123', role: 'CUSTOMER' }),
        { headers: { 'Content-Type': 'application/json', 'Accept-Encoding': 'gzip' } }
      );
      loginDuration.add(res.timings.duration);
      const ok = check(res, { 'login 200': (r) => r.status === 200 });
      errorRate.add(!ok);
    });
  }

  // 2. Get Barber Schedule (Read-heavy endpoint)
  group('barber_schedule', () => {
    const res = http.get(`${CORE_URL}/api/barbers/1/schedule?date=${data.targetDate}`, {
      headers: custHeaders,
    });
    scheduleDuration.add(res.timings.duration);
    const ok = check(res, { 'schedule 200': (r) => r.status === 200 });
    errorRate.add(!ok);
  });

  // 3. Order Detail & Barber Active Orders (N+1 JPA check)
  group('orders_read', () => {
    const res1 = http.get(`${CORE_URL}/api/orders/1`, { headers: custHeaders });
    const res2 = http.get(`${CORE_URL}/api/orders/barber/1/active`, { headers: barberHeaders });
    orderDuration.add(res1.timings.duration + res2.timings.duration);
    const ok = check(res1, { 'order 200': (r) => r.status === 200 }) &&
               check(res2, { 'active orders 200': (r) => r.status === 200 });
    errorRate.add(!ok);
  });

  // 4. Live Tracking Ping + Customer Poll
  group('tracking_flow', () => {
    const pingRes = http.post(
      `${CORE_URL}/api/tracking/ping`,
      JSON.stringify({ orderId: 1, latitude: -6.215, longitude: 106.82, heading: 180.0, speedKph: 25.0 }),
      { headers: barberHeaders }
    );
    const pollRes = http.get(`${CORE_URL}/api/tracking/order/1`, { headers: custHeaders });
    trackingDuration.add(pingRes.timings.duration + pollRes.timings.duration);
    const ok = check(pingRes, { 'ping 200': (r) => r.status === 200 }) &&
               check(pollRes, { 'track poll 200': (r) => r.status === 200 });
    errorRate.add(!ok);
  });

  // 5. AI Vision Scan Face & Recommendations (every 2nd iter)
  if (__ITER % 2 === 0) {
    group('ai_vision', () => {
      const fd = { file: http.file(faceImg, 'test_face.jpg', 'image/jpeg') };
      const scanRes = http.post(`${AI_URL}/api/ai/scan-face`, fd, {
        headers: { Authorization: `Bearer ${data.customerToken}`, 'Accept-Encoding': 'gzip' },
      });
      const recRes = http.get(`${AI_URL}/api/ai/recommendations/OVAL`, { headers: custHeaders });
      aiScanDuration.add(scanRes.timings.duration);
      const ok = check(scanRes, { 'ai scan 200': (r) => r.status === 200 }) &&
                 check(recRes, { 'ai rec 200': (r) => r.status === 200 });
      errorRate.add(!ok);
    });
  }

  sleep(0.1);
}
