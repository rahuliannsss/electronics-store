<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ page import="java.math.BigDecimal" %>
<%
    // Convert BigDecimal totalAmount to paisa (subunits) safely
    com.electronicstore.facades.dto.OrderData o =
        (com.electronicstore.facades.dto.OrderData) request.getAttribute("order");
    long amountInPaisa = 0;
    if (o != null && o.getTotalAmount() != null) {
        amountInPaisa = o.getTotalAmount().multiply(new BigDecimal(100)).longValue();
    }
    pageContext.setAttribute("amountInPaisa", amountInPaisa);
%>
<c:set var="pageTitle" value="Complete Payment" scope="request"/>
<jsp:include page="/WEB-INF/views/jsp/common/header.jsp"/>

<main style="background:linear-gradient(135deg,#0F172A 0%,#1E3A8A 100%);min-height:90vh;display:flex;align-items:center;justify-content:center;padding:40px 20px;">
    <div style="width:100%;max-width:520px;">

        <%-- Card --%>
        <div style="background:#fff;border-radius:28px;overflow:hidden;box-shadow:0 25px 60px rgba(0,0,0,.35);">

            <%-- Header Band --%>
            <div style="background:linear-gradient(135deg,#2563EB,#7C3AED);padding:32px 32px 28px;text-align:center;">
                <div style="width:68px;height:68px;background:rgba(255,255,255,.15);border-radius:50%;display:flex;align-items:center;justify-content:center;margin:0 auto 16px;backdrop-filter:blur(10px);">
                    <i class="fas fa-shield-alt" style="font-size:1.8rem;color:#fff;"></i>
                </div>
                <h2 style="color:#fff;font-weight:800;margin-bottom:6px;font-size:1.5rem;">Secure Payment</h2>
                <p style="color:rgba(255,255,255,.75);margin:0;font-size:.875rem;">Order #${order.orderCode}</p>
            </div>

            <%-- Body --%>
            <div style="padding:32px;">

                <%-- Order Summary --%>
                <div style="background:#F8FAFC;border-radius:14px;padding:16px 20px;margin-bottom:24px;">
                    <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:10px;">
                        <span style="color:#64748B;font-size:.85rem;">Order Total</span>
                        <span style="font-weight:900;font-size:1.4rem;color:#0F172A;">₹${order.formattedTotal}</span>
                    </div>
                    <div style="display:flex;justify-content:space-between;align-items:center;font-size:.8rem;color:#94A3B8;">
                        <span><i class="fas fa-user me-1"></i>${order.customerName}</span>
                        <span><i class="fas fa-envelope me-1"></i>${order.customerEmail}</span>
                    </div>
                </div>

                <%-- Pay Button --%>
                <button id="rzp-button1"
                        style="width:100%;background:linear-gradient(135deg,#2563EB,#7C3AED);color:#fff;border:none;border-radius:14px;padding:16px;font-size:1.05rem;font-weight:700;cursor:pointer;transition:all .25s ease;display:flex;align-items:center;justify-content:center;gap:10px;letter-spacing:.3px;">
                    <i class="fas fa-lock"></i>
                    Pay ₹${order.formattedTotal} Securely
                </button>
                <button id="rzp-loading"
                        style="width:100%;background:linear-gradient(135deg,#94A3B8,#64748B);color:#fff;border:none;border-radius:14px;padding:16px;font-size:1.05rem;font-weight:700;cursor:not-allowed;display:none;align-items:center;justify-content:center;gap:10px;">
                    <span class="spinner-border spinner-border-sm" role="status"></span> Opening Razorpay...
                </button>

                <%-- Trust Badges --%>
                <div style="display:flex;justify-content:center;gap:20px;margin-top:20px;font-size:.75rem;color:#94A3B8;">
                    <span><i class="fas fa-lock me-1" style="color:#10B981;"></i>SSL Secured</span>
                    <span><i class="fas fa-shield-alt me-1" style="color:#2563EB;"></i>Razorpay PCI-DSS</span>
                    <span><i class="fas fa-undo me-1" style="color:#F59E0B;"></i>Easy Refunds</span>
                </div>

                <%-- Supported Methods --%>
                <div style="margin-top:20px;padding-top:16px;border-top:1px solid #F1F5F9;text-align:center;">
                    <p style="color:#94A3B8;font-size:.75rem;margin-bottom:8px;">Pay via</p>
                    <div style="display:flex;justify-content:center;gap:10px;flex-wrap:wrap;">
                        <span style="background:#F8FAFC;border:1px solid #E2E8F0;border-radius:6px;padding:4px 10px;font-size:.75rem;font-weight:600;color:#475569;">💳 Cards</span>
                        <span style="background:#F8FAFC;border:1px solid #E2E8F0;border-radius:6px;padding:4px 10px;font-size:.75rem;font-weight:600;color:#475569;">📱 UPI</span>
                        <span style="background:#F8FAFC;border:1px solid #E2E8F0;border-radius:6px;padding:4px 10px;font-size:.75rem;font-weight:600;color:#475569;">🏦 Net Banking</span>
                        <span style="background:#F8FAFC;border:1px solid #E2E8F0;border-radius:6px;padding:4px 10px;font-size:.75rem;font-weight:600;color:#475569;">💰 Wallets</span>
                    </div>
                </div>

            </div>
        </div>

        <p style="text-align:center;margin-top:16px;color:rgba(255,255,255,.5);font-size:.8rem;">
            <a href="${pageContext.request.contextPath}/" style="color:rgba(255,255,255,.6);text-decoration:none;">← Return to Store</a>
        </p>
    </div>
</main>

<%-- Hidden form for submitting payment data to our verify endpoint --%>
<form id="razorpay-form" action="${pageContext.request.contextPath}/checkout/verify" method="POST" style="display:none;">
    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
    <input type="hidden" name="razorpay_payment_id" id="razorpay_payment_id">
    <input type="hidden" name="razorpay_order_id"   id="razorpay_order_id">
    <input type="hidden" name="razorpay_signature"  id="razorpay_signature">
    <input type="hidden" name="orderCode"           value="${order.orderCode}">
</form>

<script src="https://checkout.razorpay.com/v1/checkout.js"></script>
<script>
    var razorpayOptions = {
        "key":         "${razorpayKeyId}",
        "amount":      "${amountInPaisa}",
        "currency":    "INR",
        "name":        "ElectronicsHub",
        "description": "Payment for Order #${order.orderCode}",
        "order_id":    "${order.razorpayOrderId}",
        "image":       "https://img.icons8.com/fluency/64/electronics.png",
        "handler": function(response) {
            document.getElementById('rzp-button1').style.display = 'none';
            document.getElementById('rzp-loading').style.display = 'flex';
            document.getElementById('razorpay_payment_id').value = response.razorpay_payment_id;
            document.getElementById('razorpay_order_id').value   = response.razorpay_order_id;
            document.getElementById('razorpay_signature').value  = response.razorpay_signature;
            document.getElementById('razorpay-form').submit();
        },
        "prefill": {
            "name":  "${order.customerName}",
            "email": "${order.customerEmail}"
        },
        "theme": { "color": "#2563EB" },
        "modal": {
            "ondismiss": function() {
                document.getElementById('rzp-button1').style.display = 'flex';
                document.getElementById('rzp-loading').style.display = 'none';
            }
        }
    };

    var rzp1 = new Razorpay(razorpayOptions);

    document.getElementById('rzp-button1').addEventListener('click', function(e) {
        e.preventDefault();
        document.getElementById('rzp-button1').style.display = 'none';
        document.getElementById('rzp-loading').style.display = 'flex';
        rzp1.open();
    });

    // Auto-open on load if order_id is present
    window.addEventListener('load', function() {
        var oid = "${order.razorpayOrderId}";
        if (oid && oid.trim() !== '' && oid !== 'null') {
            document.getElementById('rzp-button1').style.display = 'none';
            document.getElementById('rzp-loading').style.display = 'flex';
            rzp1.open();
        }
    });
</script>

<jsp:include page="/WEB-INF/views/jsp/common/footer.jsp"/>
