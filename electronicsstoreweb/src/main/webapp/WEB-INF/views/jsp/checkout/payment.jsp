<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Complete Payment" scope="request"/>
<jsp:include page="/WEB-INF/views/jsp/common/header.jsp"/>

<main style="background:#F1F5F9;min-height:80vh;padding:40px 20px;">
    <div class="container" style="max-width:600px;">
        <div style="background:#fff;border-radius:24px;padding:40px;box-shadow:0 10px 30px rgba(0,0,0,0.05);text-align:center;">
            <div style="width:80px;height:80px;background:#EFF6FF;border-radius:50%;display:flex;align-items:center;justify-content:center;margin:0 auto 20px;">
                <i class="fas fa-credit-card" style="font-size:2rem;color:#2563EB;"></i>
            </div>
            <h2 style="font-weight:800;color:#1E293B;margin-bottom:10px;">Complete Your Payment</h2>
            <p style="color:#64748B;font-size:1.1rem;margin-bottom:30px;">
                Order Total: <span style="font-weight:700;color:#1E293B;">${order.formattedTotal}</span>
            </p>

            <button id="rzp-button1" class="btn btn-primary" style="padding:15px 40px;border-radius:12px;font-weight:600;font-size:1.1rem;width:100%;transition:all 0.3s ease;">
                Pay with Razorpay
            </button>
            <p style="margin-top:15px;color:#94A3B8;font-size:0.85rem;"><i class="fas fa-lock me-1"></i>Secure 256-bit encryption</p>
        </div>
    </div>
</main>

<form id="razorpay-form" action="${pageContext.request.contextPath}/checkout/verify" method="POST" style="display: none;">
    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
    <input type="hidden" name="razorpay_payment_id" id="razorpay_payment_id">
    <input type="hidden" name="razorpay_order_id" id="razorpay_order_id">
    <input type="hidden" name="razorpay_signature" id="razorpay_signature">
    <input type="hidden" name="orderCode" value="${order.orderCode}">
</form>

<script src="https://checkout.razorpay.com/v1/checkout.js"></script>
<script>
    var options = {
        "key": "${razorpayKeyId}", 
        "amount": "${order.totalAmount * 100}", 
        "currency": "INR",
        "name": "Electronics Store",
        "description": "Payment for Order #${order.orderCode}",
        "order_id": "${order.razorpayOrderId}",
        "handler": function (response){
            document.getElementById('razorpay_payment_id').value = response.razorpay_payment_id;
            document.getElementById('razorpay_order_id').value = response.razorpay_order_id;
            document.getElementById('razorpay_signature').value = response.razorpay_signature;
            document.getElementById('razorpay-form').submit();
        },
        "prefill": {
            "name": "${order.customerName}",
            "email": "${order.customerEmail}"
        },
        "theme": {
            "color": "#2563EB"
        }
    };
    var rzp1 = new Razorpay(options);
    
    // Auto open checkout on page load
    window.onload = function() {
        rzp1.open();
    };
    
    document.getElementById('rzp-button1').onclick = function(e){
        rzp1.open();
        e.preventDefault();
    }
</script>

<jsp:include page="/WEB-INF/views/jsp/common/footer.jsp"/>
