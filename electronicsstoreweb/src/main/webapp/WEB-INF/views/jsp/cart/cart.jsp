<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c"   uri="jakarta.tags.core"     %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt"      %>
<%@ taglib prefix="fn"  uri="jakarta.tags.functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <meta name="description" content="Your ElectroStore shopping cart."/>
  <title>Shopping Cart | ElectroStore</title>
  <!-- Google Fonts -->
  <link rel="preconnect" href="https://fonts.googleapis.com"/>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet"/>
  <!-- Bootstrap 5 -->
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"/>
  <!-- Font Awesome 6 -->
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css"/>
  <!-- Site CSS -->
  <link rel="stylesheet" href="${ctx}/resources/css/style.css"/>
  <style>
    .cart-section { padding: 2rem 0 4rem; background: #f4f7fb; min-height: 80vh; }
    /* Item Card */
    .cart-item-card {
      background: #fff; border-radius: 18px; padding: 1.25rem 1.5rem;
      margin-bottom: 1rem;
      box-shadow: 0 2px 12px rgba(13,27,62,0.06);
      transition: box-shadow 0.2s;
    }
    .cart-item-card:hover { box-shadow: 0 6px 24px rgba(13,27,62,0.1); }
    .cart-item-img { width: 88px; height: 88px; object-fit: contain; border-radius: 12px; background: #f8f9fc; }
    .cart-item-name { font-weight: 700; font-size: 0.97rem; color: #0d1b3e; margin-bottom: 0.15rem; }
    .cart-item-brand { font-size: 0.8rem; color: #90a4ae; }
    .cart-item-price { font-weight: 700; font-size: 1rem; color: #0d1b3e; }
    .cart-item-price-original { font-size: 0.8rem; color: #b0bec5; text-decoration: line-through; margin-right: 4px; }
    .cart-item-total { font-weight: 800; font-size: 1.05rem; color: #1565c0; }
    .delivery-estimate { font-size: 0.78rem; color: #43a047; margin-top: 0.3rem; }
    /* Quantity Selector */
    .qty-selector {
      display: inline-flex; align-items: center; border: 1.5px solid #e0e7ef;
      border-radius: 10px; overflow: hidden;
    }
    .qty-selector button {
      border: none; background: #f4f7fb; width: 34px; height: 34px;
      font-size: 1.1rem; cursor: pointer; transition: background 0.15s;
      color: #37474f;
    }
    .qty-selector button:hover { background: #e3f2fd; color: #1565c0; }
    .qty-selector input {
      width: 44px; height: 34px; border: none; text-align: center;
      font-weight: 600; font-size: 0.95rem; outline: none; color: #0d1b3e;
    }
    /* Remove */
    .btn-remove { border: none; background: none; color: #ef5350; font-size: 0.85rem; cursor: pointer; padding: 4px 8px; border-radius: 8px; transition: background 0.15s; }
    .btn-remove:hover { background: #ffebee; }
    /* Summary */
    .order-summary-card {
      background: #fff; border-radius: 20px; padding: 1.75rem;
      box-shadow: 0 4px 24px rgba(13,27,62,0.08);
      position: sticky; top: 100px;
    }
    .summary-title { font-weight: 800; font-size: 1.15rem; color: #0d1b3e; margin-bottom: 1.25rem; }
    .summary-row { display: flex; justify-content: space-between; font-size: 0.9rem; color: #546e7a; margin-bottom: 0.75rem; }
    .summary-row.total { border-top: 2px dashed #e0e7ef; padding-top: 0.75rem; margin-top: 0.5rem; }
    .summary-row.total span { font-weight: 800; font-size: 1.2rem; color: #0d1b3e; }
    .savings-badge { background: #e8f5e9; color: #2e7d32; border-radius: 10px; padding: 0.6rem 1rem; font-size: 0.85rem; font-weight: 600; text-align: center; margin: 1rem 0; }
    /* Coupon */
    .coupon-section input { border-radius: 10px 0 0 10px; border: 1.5px solid #e0e7ef; height: 44px; font-size: 0.9rem; }
    .coupon-section .btn-apply { border-radius: 0 10px 10px 0; background: #0d1b3e; color: #fff; border: none; height: 44px; font-weight: 600; font-size: 0.85rem; padding: 0 1rem; }
    .coupon-applied { background: #e8f5e9; border-radius: 10px; padding: 0.65rem 1rem; font-size: 0.85rem; color: #2e7d32; display: flex; justify-content: space-between; align-items: center; }
    .btn-checkout {
      display: block; width: 100%; height: 52px; border-radius: 14px; border: none;
      background: linear-gradient(135deg, #1565c0, #1e88e5); color: #fff;
      font-size: 1.05rem; font-weight: 700; margin-top: 1.25rem;
      box-shadow: 0 6px 20px rgba(21,101,192,0.35); transition: all 0.25s;
    }
    .btn-checkout:hover { transform: translateY(-2px); box-shadow: 0 10px 30px rgba(21,101,192,0.45); }
    .secure-icons { display: flex; justify-content: center; gap: 1.5rem; margin-top: 1rem; color: #90a4ae; font-size: 0.78rem; }
    .return-badge { text-align: center; font-size: 0.78rem; color: #607d8b; margin-top: 0.75rem; }
    /* Empty cart */
    .empty-cart { text-align: center; padding: 4rem 2rem; }
    .empty-cart .ec-icon { font-size: 5rem; margin-bottom: 1.5rem; opacity: 0.4; }
    .empty-cart h3 { font-weight: 700; color: #37474f; }
    .empty-cart p  { color: #90a4ae; }
    .breadcrumb { background: transparent; padding: 0; }
    .breadcrumb-item a { color: #1565c0; text-decoration: none; font-size: 0.875rem; }
    .breadcrumb-item.active { color: #607d8b; font-size: 0.875rem; }
    .cart-page-title { font-size: 1.6rem; font-weight: 800; color: #0d1b3e; margin-bottom: 1.5rem; }
  </style>
</head>
<body>
<jsp:include page="/WEB-INF/views/jsp/common/header.jsp"/>

<section class="cart-section">
  <div class="container">

    <!-- Breadcrumb -->
    <nav aria-label="breadcrumb" class="mb-3">
      <ol class="breadcrumb">
        <li class="breadcrumb-item"><a href="<c:url value='/'/>"><i class="fas fa-house me-1"></i>Home</a></li>
        <li class="breadcrumb-item active">Cart</li>
      </ol>
    </nav>

    <div class="row g-4">

      <!-- ══ LEFT: Cart Items ══ -->
      <div class="col-lg-8">
        <h1 class="cart-page-title">
          <i class="fas fa-cart-shopping me-2 text-primary"></i>
          Shopping Cart
          <span class="badge bg-primary rounded-pill ms-2" style="font-size:1rem;">${cartCount}</span>
        </h1>

        <!-- Empty State -->
        <c:if test="${empty cartData.cartEntries}">
          <div class="cart-item-card">
            <div class="empty-cart">
              <div class="ec-icon">🛒</div>
              <h3>Your cart is empty</h3>
              <p>Looks like you haven't added anything yet. Start exploring!</p>
              <a href="<c:url value='/products'/>" class="btn btn-primary px-4 py-2 mt-2" style="border-radius:12px;font-weight:600;">
                <i class="fas fa-arrow-right me-2"></i>Continue Shopping
              </a>
            </div>
          </div>
        </c:if>

        <!-- Cart Items -->
        <c:forEach var="entry" items="${cartData.cartEntries}">
          <div class="cart-item-card" id="cart-entry-${entry.entryNumber}">
            <div class="row align-items-center g-3">

              <!-- Image -->
              <div class="col-auto">
                <a href="<c:url value='/products/${entry.product.code}'/>">
                  <img src="<c:out value='${entry.product.imageUrl}' default='/resources/images/placeholder.png'/>"
                       alt="<c:out value='${entry.product.name}'/>"
                       class="cart-item-img" loading="lazy"/>
                </a>
              </div>

              <!-- Details -->
              <div class="col">
                <a href="<c:url value='/products/${entry.product.code}'/>" style="text-decoration:none;">
                  <div class="cart-item-name"><c:out value="${entry.product.name}"/></div>
                </a>
                <div class="cart-item-brand"><c:out value="${entry.product.brand}"/></div>
                <div class="mt-1">
                  <span class="cart-item-price-original">
                    <fmt:formatNumber value="${entry.product.originalPrice}" type="currency" currencySymbol="₹" maxFractionDigits="0"/>
                  </span>
                  <span class="cart-item-price">
                    <fmt:formatNumber value="${entry.basePrice.value}" type="currency" currencySymbol="₹" maxFractionDigits="0"/>
                  </span>
                </div>
                <div class="delivery-estimate">
                  <i class="fas fa-truck-fast me-1"></i>Delivered by
                  <fmt:formatDate value="${entry.estimatedDelivery}" pattern="EEE, dd MMM"/>
                </div>
              </div>

              <!-- Quantity + Remove -->
              <div class="col-auto text-end">
                <div class="qty-selector mb-2">
                  <button type="button" onclick="updateCartQty('${entry.entryNumber}', -1)"
                          aria-label="Decrease quantity">−</button>
                  <input type="number" id="qty-${entry.entryNumber}"
                         value="${entry.quantity}" min="1" max="10"
                         onchange="setCartQty('${entry.entryNumber}', this.value)"
                         aria-label="Quantity"/>
                  <button type="button" onclick="updateCartQty('${entry.entryNumber}', 1)"
                          aria-label="Increase quantity">+</button>
                </div>
                <div class="cart-item-total mb-1">
                  <fmt:formatNumber value="${entry.totalPrice.value}" type="currency" currencySymbol="₹" maxFractionDigits="0"/>
                </div>
                <button class="btn-remove" type="button"
                        onclick="removeFromCart('${entry.entryNumber}')"
                        title="Remove item">
                  <i class="fas fa-trash-can me-1"></i>Remove
                </button>
              </div>

            </div>
          </div>
        </c:forEach>

        <!-- Continue Shopping -->
        <c:if test="${not empty cartData.cartEntries}">
          <a href="<c:url value='/products'/>" class="d-inline-flex align-items-center gap-2 mt-2" style="color:#1565c0;font-weight:600;text-decoration:none;font-size:0.9rem;">
            <i class="fas fa-arrow-left"></i> Continue Shopping
          </a>
        </c:if>
      </div>

      <!-- ══ RIGHT: Order Summary ══ -->
      <div class="col-lg-4">
        <div class="order-summary-card">
          <div class="summary-title">Order Summary</div>

          <!-- Price Rows -->
          <div class="summary-row">
            <span>Price (<c:out value="${fn:length(cartData.cartEntries)}"/> items)</span>
            <span>
              <fmt:formatNumber value="${subtotal}" type="currency" currencySymbol="₹" maxFractionDigits="0"/>
            </span>
          </div>
          <c:if test="${discount > 0}">
            <div class="summary-row" style="color:#43a047;">
              <span>Discount</span>
              <span>−<fmt:formatNumber value="${discount}" type="currency" currencySymbol="₹" maxFractionDigits="0"/></span>
            </div>
          </c:if>
          <div class="summary-row">
            <span>Delivery Charges</span>
            <c:choose>
              <c:when test="${freeDelivery}">
                <span style="color:#43a047;font-weight:600;">FREE</span>
              </c:when>
              <c:otherwise>
                <span>₹49</span>
              </c:otherwise>
            </c:choose>
          </div>
          <div class="summary-row total">
            <span style="font-weight:800;">Total Amount</span>
            <span><fmt:formatNumber value="${total}" type="currency" currencySymbol="₹" maxFractionDigits="0"/></span>
          </div>

          <!-- Savings -->
          <c:if test="${savings > 0}">
            <div class="savings-badge">
              <i class="fas fa-tag me-1"></i>
              You save <fmt:formatNumber value="${savings}" type="currency" currencySymbol="₹" maxFractionDigits="0"/> on this order!
            </div>
          </c:if>

          <!-- Coupon -->
          <div class="mb-3">
            <label class="form-label" style="font-size:0.85rem;font-weight:600;color:#37474f;">Have a coupon?</label>
            <c:choose>
              <c:when test="${not empty appliedCoupon}">
                <div class="coupon-applied">
                  <span><i class="fas fa-check-circle me-1"></i>${appliedCoupon.code} applied ✓</span>
                  <button type="button" class="btn btn-sm btn-link text-danger p-0"
                          onclick="removeCoupon('${appliedCoupon.code}')" title="Remove coupon">
                    <i class="fas fa-xmark"></i>
                  </button>
                </div>
              </c:when>
              <c:otherwise>
                <div class="input-group coupon-section">
                  <input type="text" id="couponInput" class="form-control" placeholder="Enter coupon code" aria-label="Coupon code"/>
                  <button class="btn-apply" type="button" onclick="applyCoupon(document.getElementById('couponInput').value)">APPLY</button>
                </div>
              </c:otherwise>
            </c:choose>
          </div>

          <!-- Checkout -->
          <a href="<c:url value='/checkout'/>" class="btn-checkout text-decoration-none d-flex align-items-center justify-content-center" id="checkoutBtn">
            <i class="fas fa-lock me-2"></i>Proceed to Checkout
          </a>

          <div class="secure-icons">
            <span><i class="fas fa-shield-halved me-1"></i>Secure</span>
            <span><i class="fab fa-cc-visa me-1"></i>Visa</span>
            <span><i class="fab fa-cc-mastercard me-1"></i>MC</span>
            <span><i class="fas fa-mobile-screen me-1"></i>UPI</span>
          </div>
          <div class="return-badge"><i class="fas fa-rotate-left me-1"></i>30-day hassle-free returns</div>
        </div>
      </div>

    </div>
  </div>
</section>

<jsp:include page="/WEB-INF/views/jsp/common/footer.jsp"/>
<script>
  function updateCartQty(entryNumber, delta) {
    var input = document.getElementById('qty-' + entryNumber);
    var newQty = Math.max(1, parseInt(input.value) + delta);
    input.value = newQty;
    setCartQty(entryNumber, newQty);
  }
  function setCartQty(entryNumber, qty) {
    if (typeof updateCartQuantity === 'function') {
      updateCartQuantity(entryNumber, qty);
    } else {
      fetch('${ctx}/cart/update', {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded', 'X-CSRF-TOKEN': '${_csrf.token}' },
        body: 'entryNumber=' + entryNumber + '&quantity=' + qty
      }).then(function(r) { if (r.ok) location.reload(); });
    }
  }
  function removeFromCart(entryNumber) {
    if (typeof removeCartItem === 'function') {
      removeCartItem(entryNumber);
    } else {
      fetch('${ctx}/cart/remove', {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded', 'X-CSRF-TOKEN': '${_csrf.token}' },
        body: 'entryNumber=' + entryNumber
      }).then(function(r) { if (r.ok) location.reload(); });
    }
  }
  function applyCoupon(code) {
    if (!code) return;
    fetch('${ctx}/cart/coupon', {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded', 'X-CSRF-TOKEN': '${_csrf.token}' },
      body: 'couponCode=' + encodeURIComponent(code)
    }).then(function(r) { if (r.ok) location.reload(); });
  }
  function removeCoupon(code) {
    fetch('${ctx}/cart/coupon/remove', {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded', 'X-CSRF-TOKEN': '${_csrf.token}' },
      body: 'couponCode=' + encodeURIComponent(code)
    }).then(function(r) { if (r.ok) location.reload(); });
  }
</script>
</body>
</html>
