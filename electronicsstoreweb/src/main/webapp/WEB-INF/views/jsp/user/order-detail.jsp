<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Order ${order.orderCode}" scope="request"/>
<jsp:include page="/WEB-INF/views/jsp/common/header.jsp"/>

<div class="container py-4">
    <nav aria-label="breadcrumb" class="mb-3">
        <ol class="breadcrumb">
            <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/">Home</a></li>
            <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/orders">My Orders</a></li>
            <li class="breadcrumb-item active">#${order.orderCode}</li>
        </ol>
    </nav>

    <!-- Status Header -->
    <div style="background:linear-gradient(135deg,#0F172A,#1E3A8A);border-radius:16px;padding:24px;color:#fff;margin-bottom:24px;">
        <div class="d-flex justify-content-between align-items-center flex-wrap gap-3">
            <div>
                <p style="color:rgba(255,255,255,.6);font-size:.8rem;margin:0;">Order Number</p>
                <h2 style="font-size:1.5rem;font-weight:800;margin:4px 0;">#${order.orderCode}</h2>
                <p style="color:rgba(255,255,255,.6);font-size:.8rem;margin:0;">Placed on ${order.placedAt}</p>
            </div>
            <div class="text-end">
                <span class="status-badge status-${order.orderStatus}" style="font-size:.9rem;padding:6px 16px;">${order.orderStatusLabel}</span>
                <p style="font-size:1.75rem;font-weight:800;margin:8px 0 0;">${order.formattedTotal}</p>
            </div>
        </div>

        <!-- Order Progress Steps -->
        <div class="order-steps d-flex justify-content-between mt-4" style="position:relative;">
            <div style="position:absolute;top:14px;left:5%;right:5%;height:3px;background:rgba(255,255,255,.2);z-index:0;"></div>
            <c:forEach var="step" items="${['PENDING','CONFIRMED','PROCESSING','SHIPPED','DELIVERED']}">
                <c:set var="isDone" value="${order.orderStatus == step || (order.orderStatus == 'DELIVERED' && step != 'DELIVERED')}"/>
                <div style="text-align:center;z-index:1;flex:1;">
                    <div style="width:28px;height:28px;border-radius:50%;background:${isDone ? '#F59E0B' : 'rgba(255,255,255,.2)'};color:#fff;display:flex;align-items:center;justify-content:center;margin:0 auto;font-size:.7rem;font-weight:700;">
                        <i class="fas fa-check" style="font-size:.6rem;"></i>
                    </div>
                    <p style="font-size:.65rem;color:rgba(255,255,255,.7);margin:4px 0 0;text-transform:uppercase;letter-spacing:.3px;">${step}</p>
                </div>
            </c:forEach>
        </div>
    </div>

    <div class="row g-4">
        <!-- Order Items -->
        <div class="col-lg-8">
            <div style="background:#fff;border-radius:16px;padding:24px;box-shadow:0 2px 8px rgba(0,0,0,.06);margin-bottom:20px;">
                <h5 style="font-weight:700;margin-bottom:16px;"><i class="fas fa-box me-2 text-primary"></i>Order Items</h5>
                <c:forEach var="entry" items="${order.entries}">
                    <div class="d-flex gap-3 align-items-center py-3" style="border-bottom:1px solid #F1F5F9;">
                        <img src="${not empty entry.productImageUrl ? entry.productImageUrl : pageContext.request.contextPath.concat('/resources/images/no-image.png')}"
                             alt="${entry.productName}" style="width:70px;height:70px;object-fit:contain;border-radius:10px;background:#F8FAFC;padding:4px;">
                        <div style="flex:1;">
                            <p style="font-weight:700;margin:0;font-size:.9rem;">${entry.productName}</p>
                            <p style="color:#64748B;font-size:.8rem;margin:2px 0;">Quantity: ${entry.quantity}</p>
                            <p style="color:#64748B;font-size:.8rem;margin:0;">Unit Price: ${entry.formattedUnitPrice}</p>
                        </div>
                        <div style="font-weight:800;font-size:1rem;">${entry.formattedTotal}</div>
                    </div>
                </c:forEach>
            </div>

            <!-- Tracking -->
            <c:if test="${not empty order.trackingNumber}">
                <div style="background:#F0FDF4;border-radius:14px;padding:16px 20px;border:1px solid #A7F3D0;margin-bottom:20px;">
                    <h6 style="font-weight:700;color:#065F46;margin-bottom:4px;"><i class="fas fa-truck me-2"></i>Tracking Information</h6>
                    <p style="margin:0;color:#065F46;font-weight:600;">Tracking #: ${order.trackingNumber}</p>
                    <c:if test="${not empty order.estimatedDelivery}">
                        <p style="margin:4px 0 0;color:#065F46;font-size:.875rem;">Estimated Delivery: ${order.estimatedDelivery}</p>
                    </c:if>
                </div>
            </c:if>
        </div>

        <!-- Sidebar -->
        <div class="col-lg-4">
            <!-- Price Summary -->
            <div style="background:#fff;border-radius:16px;padding:20px;box-shadow:0 2px 8px rgba(0,0,0,.06);margin-bottom:16px;">
                <h6 style="font-weight:700;margin-bottom:12px;">Price Summary</h6>
                <div style="display:grid;gap:8px;font-size:.875rem;">
                    <div class="d-flex justify-content-between">
                        <span style="color:#64748B;">Subtotal</span>
                        <span style="font-weight:600;">₹<fmt:formatNumber value="${order.subtotal}" type="number" maxFractionDigits="0"/></span>
                    </div>
                    <c:if test="${order.discountAmount > 0}">
                        <div class="d-flex justify-content-between">
                            <span style="color:#64748B;">Discount</span>
                            <span style="font-weight:600;color:#10B981;">- ₹<fmt:formatNumber value="${order.discountAmount}" type="number" maxFractionDigits="0"/></span>
                        </div>
                    </c:if>
                    <div class="d-flex justify-content-between">
                        <span style="color:#64748B;">Shipping</span>
                        <span style="font-weight:600;color:${order.shippingCharges == 0 ? '#10B981' : '#0F172A'}">${order.shippingCharges == 0 ? 'FREE' : '₹'.concat(order.shippingCharges)}</span>
                    </div>
                    <div class="d-flex justify-content-between" style="border-top:2px solid #E2E8F0;padding-top:8px;margin-top:4px;">
                        <span style="font-weight:700;">Total</span>
                        <span style="font-weight:800;font-size:1.1rem;">${order.formattedTotal}</span>
                    </div>
                </div>
            </div>

            <!-- Payment -->
            <div style="background:#fff;border-radius:16px;padding:20px;box-shadow:0 2px 8px rgba(0,0,0,.06);margin-bottom:16px;">
                <h6 style="font-weight:700;margin-bottom:12px;">Payment</h6>
                <p style="font-size:.875rem;margin:4px 0;"><strong>Method:</strong> ${order.paymentMethodLabel}</p>
                <p style="font-size:.875rem;margin:0;">
                    <strong>Status:</strong>
                    <span style="background:${order.paymentStatus == 'PAID' ? '#D1FAE5' : '#FEF3C7'};color:${order.paymentStatus == 'PAID' ? '#065F46' : '#92400E'};padding:2px 8px;border-radius:4px;font-size:.75rem;font-weight:700;">${order.paymentStatus}</span>
                </p>
            </div>

            <!-- Shipping Address -->
            <c:if test="${not empty order.shippingAddress}">
                <div style="background:#fff;border-radius:16px;padding:20px;box-shadow:0 2px 8px rgba(0,0,0,.06);margin-bottom:16px;">
                    <h6 style="font-weight:700;margin-bottom:12px;"><i class="fas fa-map-marker-alt me-2 text-primary"></i>Shipping Address</h6>
                    <p style="font-size:.875rem;margin:0;line-height:1.7;color:#475569;">${order.shippingAddress.formattedAddress}</p>
                </div>
            </c:if>

            <!-- Cancel Button -->
            <c:if test="${order.cancellable}">
                <form action="${pageContext.request.contextPath}/orders/${order.orderCode}/cancel" method="POST">
                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                    <button type="submit" class="btn w-100" style="background:#FEE2E2;color:#991B1B;border-radius:12px;padding:12px;font-weight:700;border:none;"
                            onclick="return confirm('Are you sure you want to cancel this order?')">
                        <i class="fas fa-times-circle me-2"></i>Cancel Order
                    </button>
                </form>
            </c:if>
        </div>
    </div>
</div>

<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<jsp:include page="/WEB-INF/views/jsp/common/footer.jsp"/>
