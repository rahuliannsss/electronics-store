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
  <meta name="description" content="Secure checkout – ElectroStore"/>
  <title>Checkout | ElectroStore</title>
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
    body { background: #f4f7fb; }
    .checkout-section { padding: 2rem 0 5rem; }
    /* Step Indicator */
    .step-indicator { display: flex; align-items: center; justify-content: center; gap: 0; margin-bottom: 2.5rem; }
    .step-item { display: flex; flex-direction: column; align-items: center; position: relative; flex: 1; max-width: 200px; }
    .step-circle {
      width: 46px; height: 46px; border-radius: 50%;
      display: flex; align-items: center; justify-content: center;
      font-weight: 700; font-size: 1rem; border: 2.5px solid #e0e7ef;
      background: #fff; color: #90a4ae; transition: all 0.3s; z-index: 1;
      box-shadow: 0 2px 8px rgba(13,27,62,0.08);
    }
    .step-circle.active { border-color: #1565c0; background: #1565c0; color: #fff; box-shadow: 0 4px 16px rgba(21,101,192,0.3); }
    .step-circle.done   { border-color: #43a047; background: #43a047; color: #fff; }
    .step-label { font-size: 0.78rem; font-weight: 600; color: #90a4ae; margin-top: 6px; text-align: center; }
    .step-label.active { color: #1565c0; }
    .step-label.done   { color: #43a047; }
    .step-line { flex: 1; height: 2px; background: #e0e7ef; margin: 0 0.25rem; margin-bottom: 22px; }
    .step-line.done { background: #43a047; }
    /* Section card */
    .checkout-card { background: #fff; border-radius: 20px; padding: 1.75rem 2rem; margin-bottom: 1.25rem; box-shadow: 0 2px 12px rgba(13,27,62,0.06); }
    .checkout-card-title { font-weight: 800; font-size: 1.05rem; color: #0d1b3e; margin-bottom: 1.25rem; display: flex; align-items: center; gap: 0.6rem; }
    .checkout-card-title .step-num { width: 30px; height: 30px; border-radius: 50%; background: linear-gradient(135deg,#1565c0,#1e88e5); color:#fff; display:flex;align-items:center;justify-content:center; font-size:0.85rem; font-weight:700; flex-shrink:0; }
    /* Address cards */
    .address-radio-card { border: 2px solid #e0e7ef; border-radius: 14px; padding: 1rem 1.25rem; margin-bottom: 0.75rem; cursor: pointer; transition: border-color 0.2s, box-shadow 0.2s; }
    .address-radio-card:has(input:checked), .address-radio-card.selected { border-color: #1565c0; background: #e3f2fd; box-shadow: 0 2px 12px rgba(21,101,192,0.12); }
    .addr-name { font-weight: 700; font-size: 0.95rem; color: #0d1b3e; }
    .addr-type-badge { font-size: 0.72rem; font-weight: 700; padding: 2px 8px; border-radius: 6px; background: #e3f2fd; color: #1565c0; }
    .addr-detail { font-size: 0.85rem; color: #546e7a; margin-top: 0.25rem; }
    /* Payment cards */
    .payment-option { border: 2px solid #e0e7ef; border-radius: 14px; padding: 1rem 1.25rem; margin-bottom: 0.75rem; cursor: pointer; transition: all 0.2s; }
    .payment-option:has(input:checked), .payment-option.selected { border-color: #1565c0; background: #e3f2fd; }
    .payment-option-header { display: flex; align-items: center; gap: 0.75rem; font-weight: 600; color: #0d1b3e; }
    .payment-icon { font-size: 1.4rem; width: 36px; }
    .payment-body { margin-top: 1rem; padding-top: 1rem; border-top: 1px solid #e0e7ef; display: none; }
    .payment-body.show { display: block; }
    /* Form elements */
    .form-label { font-weight: 600; font-size: 0.85rem; color: #37474f; margin-bottom: 0.35rem; }
    .form-control, .form-select { border-radius: 10px; border: 1.5px solid #e0e7ef; height: 44px; font-size: 0.9rem; }
    .form-control:focus, .form-select:focus { border-color: #1565c0; box-shadow: 0 0 0 3px rgba(21,101,192,0.1); }
    /* Order Summary sidebar */
    .order-summary-sticky { position: sticky; top: 90px; }
    .os-card { background: #fff; border-radius: 20px; padding: 1.75rem; box-shadow: 0 4px 24px rgba(13,27,62,0.08); }
    .os-title { font-weight: 800; font-size: 1.1rem; color: #0d1b3e; margin-bottom: 1.25rem; }
    .os-item { display: flex; gap: 0.75rem; margin-bottom: 1rem; align-items: center; }
    .os-item-img { width: 52px; height: 52px; object-fit: contain; border-radius: 10px; background: #f4f7fb; flex-shrink: 0; }
    .os-item-name { font-size: 0.85rem; font-weight: 600; color: #0d1b3e; }
    .os-item-price { font-size: 0.8rem; color: #607d8b; }
    .os-divider { border: none; border-top: 1.5px dashed #e0e7ef; margin: 1rem 0; }
    .os-row { display: flex; justify-content: space-between; font-size: 0.9rem; color: #546e7a; margin-bottom: 0.65rem; }
    .os-row.total span { font-weight: 800; font-size: 1.15rem; color: #0d1b3e; }
    .btn-place-order {
      display: block; width: 100%; height: 54px; border-radius: 14px; border: none;
      background: linear-gradient(135deg, #e53935, #f44336); color: #fff;
      font-size: 1.05rem; font-weight: 800; margin-top: 1.25rem;
      box-shadow: 0 6px 20px rgba(229,57,53,0.35); transition: all 0.25s;
      cursor: pointer;
    }
    .btn-place-order:hover { transform: translateY(-2px); box-shadow: 0 10px 30px rgba(229,57,53,0.45); }
    .security-note { font-size: 0.78rem; color: #90a4ae; text-align: center; margin-top: 0.75rem; }
    .add-address-btn { border: 2px dashed #1565c0; background: transparent; color: #1565c0; border-radius: 12px; padding: 0.6rem 1.25rem; font-weight: 600; font-size: 0.9rem; cursor: pointer; transition: all 0.2s; width: 100%; }
    .add-address-btn:hover { background: #e3f2fd; }
  </style>
</head>
<body>
<jsp:include page="/WEB-INF/views/jsp/common/header.jsp"/>

<section class="checkout-section">
  <div class="container">

    <!-- Step Indicator -->
    <div class="step-indicator">
      <div class="step-item">
        <div class="step-circle active"><i class="fas fa-map-marker-alt"></i></div>
        <div class="step-label active">Delivery</div>
      </div>
      <div class="step-line"></div>
      <div class="step-item">
        <div class="step-circle"><i class="fas fa-credit-card"></i></div>
        <div class="step-label">Payment</div>
      </div>
      <div class="step-line"></div>
      <div class="step-item">
        <div class="step-circle"><i class="fas fa-check-circle"></i></div>
        <div class="step-label">Review &amp; Place</div>
      </div>
    </div>

    <form action="${ctx}/checkout/place-order" method="POST" id="checkoutForm">
      <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>

      <div class="row g-4">
        <!-- ══ LEFT: Steps ══ -->
        <div class="col-lg-8">

          <!-- STEP 1: Delivery Address -->
          <div class="checkout-card" id="step1Card">
            <div class="checkout-card-title">
              <div class="step-num">1</div> Delivery Address
            </div>

            <!-- Saved Addresses -->
            <c:forEach var="addr" items="${addresses}" varStatus="addrSt">
              <label class="address-radio-card d-block" for="addr-${addr.id}">
                <div class="d-flex align-items-start gap-3">
                  <input type="radio" id="addr-${addr.id}" name="selectedAddressId"
                         value="${addr.id}" class="mt-1" ${addrSt.first ? 'checked' : ''}/>
                  <div class="flex-grow-1">
                    <div class="d-flex align-items-center gap-2 mb-1">
                      <span class="addr-name"><c:out value="${addr.fullName}"/></span>
                      <span class="addr-type-badge"><c:out value="${addr.addressType}"/></span>
                    </div>
                    <div class="addr-detail">
                      <c:out value="${addr.line1}"/><c:if test="${not empty addr.line2}">, <c:out value="${addr.line2}"/></c:if>,
                      <c:out value="${addr.city}"/>, <c:out value="${addr.state}"/> – <c:out value="${addr.pincode}"/>
                    </div>
                    <div class="addr-detail"><i class="fas fa-phone me-1"></i><c:out value="${addr.phone}"/></div>
                  </div>
                </div>
              </label>
            </c:forEach>

            <!-- Add New Address -->
            <div class="mt-2">
              <button type="button" class="add-address-btn" data-bs-toggle="collapse" data-bs-target="#newAddressForm">
                <i class="fas fa-plus me-2"></i>Add New Address
              </button>
              <div class="collapse mt-3" id="newAddressForm">
                <div class="p-3 bg-light rounded-3">
                  <div class="row g-2 mb-2">
                    <div class="col-6">
                      <label class="form-label" for="newFullName">Full Name</label>
                      <input type="text" id="newFullName" name="newAddr.fullName" class="form-control" placeholder="John Doe"/>
                    </div>
                    <div class="col-6">
                      <label class="form-label" for="newPhone">Phone</label>
                      <input type="tel" id="newPhone" name="newAddr.phone" class="form-control" placeholder="+91"/>
                    </div>
                  </div>
                  <div class="mb-2">
                    <label class="form-label" for="newLine1">Address Line 1</label>
                    <input type="text" id="newLine1" name="newAddr.line1" class="form-control" placeholder="Street, Building"/>
                  </div>
                  <div class="mb-2">
                    <label class="form-label" for="newLine2">Address Line 2 (optional)</label>
                    <input type="text" id="newLine2" name="newAddr.line2" class="form-control" placeholder="Landmark"/>
                  </div>
                  <div class="row g-2 mb-2">
                    <div class="col-4">
                      <label class="form-label" for="newCity">City</label>
                      <input type="text" id="newCity" name="newAddr.city" class="form-control" placeholder="Mumbai"/>
                    </div>
                    <div class="col-4">
                      <label class="form-label" for="newState">State</label>
                      <input type="text" id="newState" name="newAddr.state" class="form-control" placeholder="Maharashtra"/>
                    </div>
                    <div class="col-4">
                      <label class="form-label" for="newPincode">Pincode</label>
                      <input type="text" id="newPincode" name="newAddr.pincode" class="form-control" placeholder="400001" maxlength="6"/>
                    </div>
                  </div>
                  <div class="mb-3">
                    <label class="form-label">Address Type</label>
                    <div class="d-flex gap-3">
                      <div class="form-check">
                        <input class="form-check-input" type="radio" name="newAddr.addressType" id="typeHome" value="HOME" checked/>
                        <label class="form-check-label" for="typeHome">🏠 Home</label>
                      </div>
                      <div class="form-check">
                        <input class="form-check-input" type="radio" name="newAddr.addressType" id="typeOffice" value="OFFICE"/>
                        <label class="form-check-label" for="typeOffice">🏢 Office</label>
                      </div>
                    </div>
                  </div>
                  <button type="button" class="btn btn-primary btn-sm" style="border-radius:10px;"
                          onclick="saveNewAddress()">
                    <i class="fas fa-save me-1"></i>Save Address
                  </button>
                </div>
              </div>
            </div>
          </div>

          <!-- STEP 2: Payment Method -->
          <div class="checkout-card" id="step2Card">
            <div class="checkout-card-title">
              <div class="step-num">2</div> Payment Method
            </div>

            <!-- Credit/Debit Card -->
            <label class="payment-option d-block" for="payCCard">
              <div class="payment-option-header">
                <input type="radio" id="payCCard" name="paymentMethod" value="CARD"
                       onchange="showPaymentBody('cardBody')"/>
                <span class="payment-icon">💳</span>
                <span>Credit / Debit Card</span>
                <div class="ms-auto d-flex gap-1">
                  <i class="fab fa-cc-visa text-primary fs-5"></i>
                  <i class="fab fa-cc-mastercard text-danger fs-5"></i>
                </div>
              </div>
              <div class="payment-body" id="cardBody">
                <div class="mb-2">
                  <label class="form-label" for="cardNumber">Card Number</label>
                  <input type="text" id="cardNumber" name="card.number" class="form-control"
                         placeholder="1234 5678 9012 3456" maxlength="19"
                         oninput="formatCardNumber(this)"/>
                </div>
                <div class="mb-2">
                  <label class="form-label" for="cardName">Name on Card</label>
                  <input type="text" id="cardName" name="card.name" class="form-control" placeholder="JOHN DOE"/>
                </div>
                <div class="row g-2">
                  <div class="col-6">
                    <label class="form-label" for="cardExpiry">Expiry (MM/YY)</label>
                    <input type="text" id="cardExpiry" name="card.expiry" class="form-control"
                           placeholder="MM/YY" maxlength="5" oninput="formatExpiry(this)"/>
                  </div>
                  <div class="col-6">
                    <label class="form-label" for="cardCvv">CVV</label>
                    <input type="password" id="cardCvv" name="card.cvv" class="form-control"
                           placeholder="•••" maxlength="4"/>
                  </div>
                </div>
              </div>
            </label>

            <!-- UPI -->
            <label class="payment-option d-block" for="payUpi">
              <div class="payment-option-header">
                <input type="radio" id="payUpi" name="paymentMethod" value="UPI"
                       onchange="showPaymentBody('upiBody')"/>
                <span class="payment-icon">📱</span>
                <span>UPI Payment</span>
              </div>
              <div class="payment-body" id="upiBody">
                <label class="form-label" for="upiId">UPI ID</label>
                <input type="text" id="upiId" name="upi.id" class="form-control" placeholder="yourname@upi"/>
              </div>
            </label>

            <!-- Net Banking -->
            <label class="payment-option d-block" for="payNB">
              <div class="payment-option-header">
                <input type="radio" id="payNB" name="paymentMethod" value="NET_BANKING"
                       onchange="showPaymentBody('nbBody')"/>
                <span class="payment-icon">🏦</span>
                <span>Net Banking</span>
              </div>
              <div class="payment-body" id="nbBody">
                <label class="form-label" for="bankSelect">Select Bank</label>
                <select id="bankSelect" name="netBanking.bank" class="form-select">
                  <option value="">-- Choose Bank --</option>
                  <option value="SBI">State Bank of India</option>
                  <option value="HDFC">HDFC Bank</option>
                  <option value="ICICI">ICICI Bank</option>
                  <option value="AXIS">Axis Bank</option>
                  <option value="KOTAK">Kotak Mahindra Bank</option>
                  <option value="OTHER">Other</option>
                </select>
              </div>
            </label>

            <!-- Cash on Delivery -->
            <label class="payment-option d-block" for="payCod">
              <div class="payment-option-header">
                <input type="radio" id="payCod" name="paymentMethod" value="COD"
                       onchange="showPaymentBody('codBody')"/>
                <span class="payment-icon">💵</span>
                <span>Cash on Delivery</span>
              </div>
              <div class="payment-body" id="codBody">
                <div class="alert alert-info py-2 mb-0" style="border-radius:10px;font-size:0.85rem;">
                  <i class="fas fa-info-circle me-2"></i>Pay with cash when your order is delivered. ₹49 COD fee may apply.
                </div>
              </div>
            </label>
          </div>

        </div>

        <!-- ══ RIGHT: Order Summary ══ -->
        <div class="col-lg-4">
          <div class="order-summary-sticky">
            <div class="os-card">
              <div class="os-title">Order Review</div>

              <!-- Items preview -->
              <c:forEach var="entry" items="${cartData.cartEntries}">
                <div class="os-item">
                  <img src="<c:out value='${entry.product.imageUrl}' default='/resources/images/placeholder.png'/>"
                       alt="<c:out value='${entry.product.name}'/>"
                       class="os-item-img" loading="lazy"/>
                  <div class="flex-grow-1">
                    <div class="os-item-name"><c:out value="${entry.product.name}"/></div>
                    <div class="os-item-price">
                      Qty: ${entry.quantity} ×
                      <fmt:formatNumber value="${entry.basePrice.value}" type="currency" currencySymbol="₹" maxFractionDigits="0"/>
                    </div>
                  </div>
                  <div class="fw-700 text-dark">
                    <fmt:formatNumber value="${entry.totalPrice.value}" type="currency" currencySymbol="₹" maxFractionDigits="0"/>
                  </div>
                </div>
              </c:forEach>

              <hr class="os-divider"/>

              <!-- Coupon -->
              <div class="input-group mb-3">
                <input type="text" id="checkoutCoupon" class="form-control"
                       placeholder="Coupon code" style="border-radius:10px 0 0 10px;height:42px;font-size:0.85rem;"/>
                <button type="button" class="btn btn-dark" style="border-radius:0 10px 10px 0;font-size:0.85rem;font-weight:600;"
                        onclick="applyCoupon(document.getElementById('checkoutCoupon').value)">
                  APPLY
                </button>
              </div>

              <!-- Breakdown -->
              <div class="os-row">
                <span>Subtotal</span>
                <span><fmt:formatNumber value="${subtotal}" type="currency" currencySymbol="₹" maxFractionDigits="0"/></span>
              </div>
              <c:if test="${discount > 0}">
                <div class="os-row" style="color:#43a047;">
                  <span>Discount</span>
                  <span>−<fmt:formatNumber value="${discount}" type="currency" currencySymbol="₹" maxFractionDigits="0"/></span>
                </div>
              </c:if>
              <div class="os-row">
                <span>Delivery</span>
                <c:choose>
                  <c:when test="${freeDelivery}"><span style="color:#43a047;font-weight:600;">FREE</span></c:when>
                  <c:otherwise><span>₹49</span></c:otherwise>
                </c:choose>
              </div>
              <div class="os-row total">
                <span>Total</span>
                <span><fmt:formatNumber value="${total}" type="currency" currencySymbol="₹" maxFractionDigits="0"/></span>
              </div>

              <!-- Place Order -->
              <button type="submit" class="btn-place-order" id="placeOrderBtn">
                <i class="fas fa-lock me-2"></i>Place Order
              </button>

              <p class="security-note mt-2">
                <i class="fas fa-shield-halved me-1"></i>
                Order will be placed after payment confirmation.<br/>
                <i class="fas fa-lock me-1"></i>256-bit SSL Encrypted
              </p>

              <div class="d-flex justify-content-center gap-3 mt-2" style="color:#90a4ae;font-size:1.5rem;">
                <i class="fab fa-cc-visa"></i>
                <i class="fab fa-cc-mastercard"></i>
                <i class="fab fa-cc-paypal"></i>
                <i class="fas fa-mobile-screen-button"></i>
              </div>
            </div>
          </div>
        </div>

      </div>
    </form>
  </div>
</section>

<jsp:include page="/WEB-INF/views/jsp/common/footer.jsp"/>
<script>
  function showPaymentBody(bodyId) {
    document.querySelectorAll('.payment-body').forEach(function(el){ el.classList.remove('show'); });
    var target = document.getElementById(bodyId);
    if (target) target.classList.add('show');
  }
  function formatCardNumber(input) {
    var v = input.value.replace(/\D/g,'').substring(0,16);
    input.value = v.match(/.{1,4}/g) ? v.match(/.{1,4}/g).join(' ') : v;
  }
  function formatExpiry(input) {
    var v = input.value.replace(/\D/g,'').substring(0,4);
    if (v.length >= 3) v = v.substring(0,2) + '/' + v.substring(2);
    input.value = v;
  }
  function saveNewAddress() {
    alert('Address saved! (AJAX integration with ${ctx}/checkout/save-address)');
  }
  function applyCoupon(code) {
    if (!code) return;
    fetch('${ctx}/cart/coupon', {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded', 'X-CSRF-TOKEN': '${_csrf.token}' },
      body: 'couponCode=' + encodeURIComponent(code)
    }).then(function(r) { if (r.ok) location.reload(); });
  }
  document.getElementById('checkoutForm') && document.getElementById('checkoutForm').addEventListener('submit', function() {
    var btn = document.getElementById('placeOrderBtn');
    btn.disabled = true;
    btn.innerHTML = '<i class="fas fa-spinner fa-spin me-2"></i>Placing Order...';
  });
</script>
</body>
</html>
