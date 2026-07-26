<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c"   uri="jakarta.tags.core"     %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt"      %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <meta name="description" content="Order placed successfully – ElectroStore"/>
  <title>Order Confirmed! | ElectroStore</title>
  <link rel="preconnect" href="https://fonts.googleapis.com"/>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800;900&display=swap" rel="stylesheet"/>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"/>
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css"/>
  <link rel="stylesheet" href="${ctx}/resources/css/style.css"/>
  <style>
    *, *::before, *::after { box-sizing: border-box; }
    body {
      margin: 0; font-family: 'Inter', sans-serif;
      background: linear-gradient(135deg, #f0f4ff 0%, #e3f2fd 50%, #e8f5e9 100%);
      min-height: 100vh; display: flex; align-items: center; justify-content: center;
      padding: 2rem 1rem; position: relative; overflow: hidden;
    }
    /* Confetti canvas */
    #confettiCanvas { position: fixed; inset: 0; pointer-events: none; z-index: 0; }

    .success-wrapper { max-width: 640px; width: 100%; position: relative; z-index: 1; }

    /* Animated checkmark */
    .check-circle {
      width: 96px; height: 96px; border-radius: 50%;
      background: linear-gradient(135deg, #43a047, #66bb6a);
      display: flex; align-items: center; justify-content: center;
      margin: 0 auto 1.75rem;
      box-shadow: 0 8px 32px rgba(67,160,71,0.35);
      animation: checkPop 0.6s cubic-bezier(0.36, 0.07, 0.19, 0.97) both;
    }
    @keyframes checkPop {
      0%   { transform: scale(0); opacity: 0; }
      60%  { transform: scale(1.15); }
      100% { transform: scale(1); opacity: 1; }
    }
    .check-svg { width: 48px; height: 48px; stroke: #fff; stroke-width: 3; fill: none;
                 stroke-dasharray: 100; stroke-dashoffset: 100;
                 animation: drawCheck 0.6s 0.3s ease forwards; stroke-linecap: round; stroke-linejoin: round; }
    @keyframes drawCheck { to { stroke-dashoffset: 0; } }

    .success-title { font-size: 2rem; font-weight: 900; color: #0d1b3e; text-align: center; margin-bottom: 0.35rem; }
    .success-sub   { font-size: 1rem; color: #607d8b; text-align: center; margin-bottom: 2rem; }
    .order-code-badge {
      background: #0d1b3e; color: #4fc3f7; font-family: 'Courier New', monospace;
      font-size: 1.4rem; font-weight: 700; letter-spacing: 2px;
      border-radius: 12px; padding: 0.6rem 1.5rem;
      display: inline-block; margin-bottom: 0.5rem;
    }
    /* Summary card */
    .order-summary-card {
      background: #fff; border-radius: 20px; padding: 1.75rem 2rem;
      box-shadow: 0 8px 40px rgba(13,27,62,0.1); margin: 1.75rem 0;
    }
    .os-card-title { font-weight: 800; font-size: 1.05rem; color: #0d1b3e; margin-bottom: 1.25rem; }
    .os-detail-row { display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 0.85rem; }
    .os-detail-label { font-size: 0.875rem; color: #90a4ae; font-weight: 500; }
    .os-detail-value { font-size: 0.9rem; color: #0d1b3e; font-weight: 600; text-align: right; max-width: 60%; }
    /* Action buttons */
    .action-buttons { display: flex; flex-wrap: wrap; gap: 0.75rem; justify-content: center; margin-bottom: 2rem; }
    .btn-action-primary {
      flex: 1; min-width: 160px; height: 48px; border-radius: 12px; border: none;
      background: linear-gradient(135deg, #1565c0, #1e88e5); color: #fff;
      font-weight: 700; font-size: 0.9rem; text-decoration: none;
      display: flex; align-items: center; justify-content: center; gap: 0.5rem;
      transition: all 0.25s; box-shadow: 0 4px 16px rgba(21,101,192,0.3);
    }
    .btn-action-primary:hover { transform: translateY(-2px); box-shadow: 0 8px 24px rgba(21,101,192,0.4); color: #fff; }
    .btn-action-secondary {
      flex: 1; min-width: 160px; height: 48px; border-radius: 12px;
      border: 2px solid #e0e7ef; background: #fff; color: #0d1b3e;
      font-weight: 600; font-size: 0.9rem; text-decoration: none;
      display: flex; align-items: center; justify-content: center; gap: 0.5rem;
      transition: all 0.25s;
    }
    .btn-action-secondary:hover { border-color: #1565c0; color: #1565c0; background: #e3f2fd; }
    /* Progress steps */
    .progress-steps { display: flex; align-items: center; justify-content: center; gap: 0; margin: 2rem 0; }
    .ps-item { display: flex; flex-direction: column; align-items: center; flex: 1; max-width: 120px; }
    .ps-dot { width: 40px; height: 40px; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-size: 1rem; z-index: 1; }
    .ps-dot.done   { background: linear-gradient(135deg,#43a047,#66bb6a); color:#fff; box-shadow: 0 4px 12px rgba(67,160,71,0.35); }
    .ps-dot.active { background: linear-gradient(135deg,#1565c0,#1e88e5); color:#fff; box-shadow: 0 4px 12px rgba(21,101,192,0.3); animation: pulse 1.5s ease-in-out infinite; }
    .ps-dot.pending { background: #f4f7fb; color:#b0bec5; border: 2px solid #e0e7ef; }
    @keyframes pulse { 0%,100%{box-shadow:0 4px 12px rgba(21,101,192,0.3)} 50%{box-shadow:0 4px 20px rgba(21,101,192,0.55)} }
    .ps-line { flex: 1; height: 3px; background: #e0e7ef; margin-bottom: 22px; }
    .ps-line.done { background: linear-gradient(135deg,#43a047,#66bb6a); }
    .ps-label { font-size: 0.72rem; font-weight: 600; color: #90a4ae; margin-top: 6px; text-align: center; }
    .ps-label.done { color: #43a047; }
    .ps-label.active { color: #1565c0; }

    .text-center { text-align: center; }
    .whats-next-title { font-weight: 700; font-size: 1rem; color: #0d1b3e; margin-bottom: 1rem; }
  </style>
</head>
<body>
  <canvas id="confettiCanvas"></canvas>

  <div class="success-wrapper">
    <div class="text-center">
      <!-- Animated checkmark -->
      <div class="check-circle">
        <svg class="check-svg" viewBox="0 0 52 52">
          <polyline points="14,27 23,36 38,18"/>
        </svg>
      </div>

      <h1 class="success-title">Order Placed Successfully! 🎉</h1>
      <p class="success-sub">
        Thank you, <strong><c:out value="${customerName}" default="valued customer"/></strong>! Your order has been confirmed.
      </p>

      <div class="order-code-badge">
        #<c:out value="${order.orderCode}" default="ORD-000000"/>
      </div>
    </div>

    <!-- Order Summary Card -->
    <div class="order-summary-card">
      <div class="os-card-title"><i class="fas fa-receipt me-2 text-primary"></i>Order Details</div>
      <div class="os-detail-row">
        <span class="os-detail-label"><i class="fas fa-calendar-check me-2"></i>Order Date</span>
        <span class="os-detail-value">
          <fmt:formatDate value="${order.placedDate}" pattern="dd MMM yyyy, h:mm a"/>
        </span>
      </div>
      <div class="os-detail-row">
        <span class="os-detail-label"><i class="fas fa-truck-fast me-2"></i>Estimated Delivery</span>
        <span class="os-detail-value" style="color:#43a047;font-weight:700;">
          <fmt:formatDate value="${order.estimatedDelivery}" pattern="EEE, dd MMM yyyy"/>
        </span>
      </div>
      <div class="os-detail-row">
        <span class="os-detail-label"><i class="fas fa-credit-card me-2"></i>Payment Method</span>
        <span class="os-detail-value"><c:out value="${order.paymentMethod}" default="Online Payment"/></span>
      </div>
      <div class="os-detail-row">
        <span class="os-detail-label"><i class="fas fa-location-dot me-2"></i>Shipping To</span>
        <span class="os-detail-value">
          <c:out value="${order.shippingAddress.line1}" default="Your saved address"/>,
          <c:out value="${order.shippingAddress.city}"/>
        </span>
      </div>
      <div class="os-detail-row" style="border-top:1.5px dashed #e0e7ef;padding-top:0.85rem;margin-top:0.25rem;">
        <span class="os-detail-label" style="font-weight:700;color:#0d1b3e;">Total Amount</span>
        <span class="os-detail-value" style="font-size:1.1rem;color:#1565c0;">
          <fmt:formatNumber value="${order.totalPrice.value}" type="currency" currencySymbol="₹" maxFractionDigits="0"/>
        </span>
      </div>
    </div>

    <!-- Action Buttons -->
    <div class="action-buttons">
      <a href="<c:url value='/orders/${order.orderCode}'/>" class="btn-action-primary">
        <i class="fas fa-file-invoice"></i> View Order Details
      </a>
      <a href="<c:url value='/orders/${order.orderCode}/invoice'/>" class="btn-action-secondary">
        <i class="fas fa-download"></i> Download Invoice
      </a>
      <a href="<c:url value='/'/>" class="btn-action-secondary">
        <i class="fas fa-store"></i> Continue Shopping
      </a>
    </div>

    <!-- What's Next -->
    <div class="order-summary-card pt-2">
      <div class="whats-next-title text-center"><i class="fas fa-route me-2 text-primary"></i>What's Next?</div>
      <div class="progress-steps">
        <div class="ps-item">
          <div class="ps-dot done"><i class="fas fa-check"></i></div>
          <div class="ps-label done">Order<br/>Confirmed</div>
        </div>
        <div class="ps-line done"></div>
        <div class="ps-item">
          <div class="ps-dot active"><i class="fas fa-box-open"></i></div>
          <div class="ps-label active">Processing</div>
        </div>
        <div class="ps-line"></div>
        <div class="ps-item">
          <div class="ps-dot pending"><i class="fas fa-truck"></i></div>
          <div class="ps-label">Shipped</div>
        </div>
        <div class="ps-line"></div>
        <div class="ps-item">
          <div class="ps-dot pending"><i class="fas fa-house-circle-check"></i></div>
          <div class="ps-label">Delivered</div>
        </div>
      </div>
      <p class="text-center mb-0" style="font-size:0.82rem;color:#90a4ae;">
        You'll receive email and SMS updates at every step.
      </p>
    </div>
  </div>

  <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
  <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
  <script src="${ctx}/resources/js/main.js"></script>
  <script>
    /* ── Confetti ─────────────────────────── */
    (function () {
      var canvas = document.getElementById('confettiCanvas');
      var ctx = canvas.getContext('2d');
      canvas.width = window.innerWidth;
      canvas.height = window.innerHeight;
      window.addEventListener('resize', function () { canvas.width = window.innerWidth; canvas.height = window.innerHeight; });
      var colors = ['#1565c0','#1e88e5','#43a047','#66bb6a','#ffa726','#ef5350','#ab47bc','#26c6da'];
      var pieces = [];
      for (var i = 0; i < 180; i++) {
        pieces.push({
          x: Math.random() * canvas.width, y: -Math.random() * canvas.height,
          w: Math.random() * 10 + 5, h: Math.random() * 6 + 3,
          color: colors[Math.floor(Math.random() * colors.length)],
          vx: (Math.random() - 0.5) * 3, vy: Math.random() * 3 + 2,
          rot: Math.random() * 360, vrot: (Math.random() - 0.5) * 4
        });
      }
      var alive = true;
      var startTime = Date.now();
      function animate() {
        if (!alive) return;
        ctx.clearRect(0, 0, canvas.width, canvas.height);
        pieces.forEach(function (p) {
          p.x += p.vx; p.y += p.vy; p.rot += p.vrot;
          ctx.save();
          ctx.translate(p.x, p.y); ctx.rotate(p.rot * Math.PI / 180);
          ctx.fillStyle = p.color; ctx.globalAlpha = 0.85;
          ctx.fillRect(-p.w / 2, -p.h / 2, p.w, p.h);
          ctx.restore();
        });
        pieces = pieces.filter(function (p) { return p.y < canvas.height + 20; });
        if (pieces.length > 0 && Date.now() - startTime < 6000) requestAnimationFrame(animate);
        else ctx.clearRect(0, 0, canvas.width, canvas.height);
      }
      animate();
    })();
  </script>
</body>
</html>
