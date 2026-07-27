<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Order #${order.orderCode}" scope="request"/>
<c:set var="activeAdminMenu" value="orders" scope="request"/>
<jsp:include page="/WEB-INF/views/jsp/admin/common/admin-header.jsp"/>

<style>
    .detail-card {
        background: #fff;
        border-radius: 16px;
        padding: 24px;
        box-shadow: 0 2px 12px rgba(0,0,0,.06);
        margin-bottom: 20px;
    }
    .detail-card h6 { font-weight: 700; color: #0F172A; border-bottom: 1px solid #F1F5F9; padding-bottom: 12px; margin-bottom: 16px; }
    .detail-row { display: flex; justify-content: space-between; align-items: center; padding: 8px 0; border-bottom: 1px solid #F8FAFC; }
    .detail-row:last-child { border-bottom: none; }
    .detail-label { color: #64748B; font-size: .875rem; }
    .detail-value { font-weight: 600; color: #0F172A; font-size: .9rem; }
    .status-badge { padding: 4px 12px; border-radius: 20px; font-size: .75rem; font-weight: 700; letter-spacing: .3px; text-transform: uppercase; }
    .badge-PENDING { background: #FFF7ED; color: #F59E0B; }
    .badge-PAID { background: #F0FDF4; color: #10B981; }
    .badge-FAILED { background: #FFF1F2; color: #F43F5E; }
    .badge-CONFIRMED { background: #EFF6FF; color: #2563EB; }
    .badge-SHIPPED { background: #F5F3FF; color: #7C3AED; }
    .badge-DELIVERED { background: #F0FDF4; color: #10B981; }
    .badge-CANCELLED { background: #FFF1F2; color: #F43F5E; }
    .timeline-dot { width: 10px; height: 10px; border-radius: 50%; background: #2563EB; display: inline-block; margin-right: 8px; }
</style>

<div class="d-flex align-items-center gap-3 mb-4">
    <a href="${pageContext.request.contextPath}/admin/orders"
       style="background:#F1F5F9;border:none;border-radius:10px;padding:8px 16px;font-size:.875rem;font-weight:600;color:#475569;text-decoration:none;display:inline-flex;align-items:center;gap:6px;">
        <i class="fas fa-arrow-left"></i> Back to Orders
    </a>
    <div>
        <h4 style="margin:0;font-weight:800;color:#0F172A;">Order <span style="color:#2563EB;">#${order.orderCode}</span></h4>
        <span style="color:#64748B;font-size:.8rem;">Placed on ${order.placedAt}</span>
    </div>
    <div class="ms-auto d-flex gap-2 align-items-center">
        <span class="status-badge badge-${order.orderStatus}">${order.orderStatusLabel}</span>
        <span class="status-badge badge-${order.paymentStatus}">${order.paymentStatus}</span>
    </div>
</div>

<c:if test="${not empty errorMessage}">
    <div class="alert alert-danger rounded-3 mb-4">${errorMessage}</div>
</c:if>

<div class="row gx-4">

    <%-- ── LEFT COLUMN ─────────────────────────────────────────────────── --%>
    <div class="col-lg-8">

        <%-- Order Items --%>
        <div class="detail-card">
            <h6><i class="fas fa-box-open me-2 text-primary"></i>Order Items (${order.entries.size()} items)</h6>
            <div class="table-responsive">
                <table class="table align-middle mb-0" style="font-size:.875rem;">
                    <thead>
                        <tr style="color:#94A3B8;font-size:.75rem;text-transform:uppercase;letter-spacing:.5px;">
                            <th style="padding:8px 4px;">Product</th>
                            <th style="padding:8px 4px;">Unit Price</th>
                            <th style="padding:8px 4px;">Qty</th>
                            <th style="padding:8px 4px;text-align:right;">Total</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="entry" items="${order.entries}">
                            <tr>
                                <td style="padding:12px 4px;">
                                    <div class="d-flex align-items-center gap-3">
                                        <div style="width:52px;height:52px;background:#F8FAFC;border-radius:10px;overflow:hidden;flex-shrink:0;">
                                            <c:choose>
                                                <c:when test="${not empty entry.productImageUrl}">
                                                    <img src="${entry.productImageUrl}" alt="${entry.productName}"
                                                         style="width:100%;height:100%;object-fit:cover;">
                                                </c:when>
                                                <c:otherwise>
                                                    <div style="width:100%;height:100%;display:flex;align-items:center;justify-content:center;font-size:1.5rem;">📦</div>
                                                </c:otherwise>
                                            </c:choose>
                                        </div>
                                        <div>
                                            <div style="font-weight:700;color:#0F172A;">${entry.productName}</div>
                                            <div style="font-size:.75rem;color:#94A3B8;">SKU: ${entry.productSlug}</div>
                                        </div>
                                    </div>
                                </td>
                                <td style="padding:12px 4px;color:#475569;">₹${entry.formattedUnitPrice}</td>
                                <td style="padding:12px 4px;">
                                    <span style="background:#EFF6FF;color:#2563EB;padding:3px 10px;border-radius:20px;font-weight:700;font-size:.8rem;">×${entry.quantity}</span>
                                </td>
                                <td style="padding:12px 4px;text-align:right;font-weight:700;color:#0F172A;">₹${entry.formattedTotal}</td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty order.entries}">
                            <tr><td colspan="4" class="text-center text-muted py-4">No items found</td></tr>
                        </c:if>
                    </tbody>
                </table>
            </div>
        </div>

        <%-- Shipping Address --%>
        <c:if test="${not empty order.shippingAddress}">
        <div class="detail-card">
            <h6><i class="fas fa-map-marker-alt me-2 text-primary"></i>Shipping Address</h6>
            <p style="margin:0;color:#475569;line-height:1.7;">${order.shippingAddress.formattedAddress}</p>
            <p style="margin-top:8px;color:#475569;"><i class="fas fa-phone me-1 text-muted"></i> ${order.shippingAddress.phone}</p>
        </div>
        </c:if>

        <%-- Update Status Form --%>
        <div class="detail-card">
            <h6><i class="fas fa-edit me-2 text-primary"></i>Update Order Status</h6>
            <form action="${pageContext.request.contextPath}/admin/orders/${order.orderCode}/status" method="POST" class="d-flex gap-3 align-items-end">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                <div style="flex:1;">
                    <label class="form-label" style="font-size:.8rem;font-weight:600;color:#64748B;">New Status</label>
                    <select name="newStatus" class="form-select form-select-sm" style="border-radius:10px;">
                        <option value="PENDING"    ${order.orderStatus == 'PENDING' ? 'selected' : ''}>Pending</option>
                        <option value="CONFIRMED"  ${order.orderStatus == 'CONFIRMED' ? 'selected' : ''}>Confirmed</option>
                        <option value="PROCESSING" ${order.orderStatus == 'PROCESSING' ? 'selected' : ''}>Processing</option>
                        <option value="SHIPPED"    ${order.orderStatus == 'SHIPPED' ? 'selected' : ''}>Shipped</option>
                        <option value="DELIVERED"  ${order.orderStatus == 'DELIVERED' ? 'selected' : ''}>Delivered</option>
                        <option value="CANCELLED"  ${order.orderStatus == 'CANCELLED' ? 'selected' : ''}>Cancelled</option>
                    </select>
                </div>
                <button type="submit" class="btn btn-primary btn-sm" style="border-radius:10px;padding:7px 20px;font-weight:700;">
                    <i class="fas fa-save me-1"></i>Update
                </button>
            </form>
        </div>

    </div>

    <%-- ── RIGHT COLUMN ────────────────────────────────────────────────── --%>
    <div class="col-lg-4">

        <%-- Customer Details --%>
        <div class="detail-card">
            <h6><i class="fas fa-user me-2 text-primary"></i>Customer</h6>
            <div class="detail-row">
                <span class="detail-label"><i class="fas fa-user-circle me-1"></i> Name</span>
                <span class="detail-value">${order.customerName}</span>
            </div>
            <div class="detail-row">
                <span class="detail-label"><i class="fas fa-envelope me-1"></i> Email</span>
                <span class="detail-value" style="font-size:.8rem;">${order.customerEmail}</span>
            </div>
        </div>

        <%-- Payment Details --%>
        <div class="detail-card">
            <h6><i class="fas fa-credit-card me-2 text-primary"></i>Payment Details</h6>
            <div class="detail-row">
                <span class="detail-label">Method</span>
                <span class="detail-value">${order.paymentMethodLabel}</span>
            </div>
            <div class="detail-row">
                <span class="detail-label">Status</span>
                <span class="status-badge badge-${order.paymentStatus}">${order.paymentStatus}</span>
            </div>
            <c:if test="${not empty order.razorpayOrderId}">
            <div class="detail-row">
                <span class="detail-label">Razorpay Order</span>
                <span style="font-size:.72rem;font-weight:600;color:#475569;word-break:break-all;">${order.razorpayOrderId}</span>
            </div>
            </c:if>
            <c:if test="${not empty order.razorpayPaymentId}">
            <div class="detail-row">
                <span class="detail-label">Payment ID</span>
                <span style="font-size:.72rem;font-weight:600;color:#10B981;word-break:break-all;">${order.razorpayPaymentId}</span>
            </div>
            </c:if>
        </div>

        <%-- Order Summary --%>
        <div class="detail-card">
            <h6><i class="fas fa-receipt me-2 text-primary"></i>Order Summary</h6>
            <div class="detail-row">
                <span class="detail-label">Subtotal</span>
                <span class="detail-value">₹${order.subtotal}</span>
            </div>
            <div class="detail-row">
                <span class="detail-label">Shipping</span>
                <span class="detail-value">₹${order.shippingCharges}</span>
            </div>
            <c:if test="${order.discountAmount > 0}">
            <div class="detail-row">
                <span class="detail-label">Discount</span>
                <span class="detail-value" style="color:#10B981;">−₹${order.discountAmount}</span>
            </div>
            </c:if>
            <c:if test="${not empty order.couponCode}">
            <div class="detail-row">
                <span class="detail-label">Coupon</span>
                <span class="detail-value" style="color:#7C3AED;">${order.couponCode}</span>
            </div>
            </c:if>
            <div style="margin-top:12px;padding-top:12px;border-top:2px solid #EFF6FF;display:flex;justify-content:space-between;align-items:center;">
                <span style="font-weight:800;font-size:1rem;color:#0F172A;">Grand Total</span>
                <span style="font-weight:900;font-size:1.25rem;color:#2563EB;">₹${order.formattedTotal}</span>
            </div>
        </div>

        <%-- Tracking --%>
        <c:if test="${not empty order.trackingNumber}">
        <div class="detail-card">
            <h6><i class="fas fa-shipping-fast me-2 text-primary"></i>Tracking</h6>
            <div class="detail-row">
                <span class="detail-label">Tracking No.</span>
                <span class="detail-value">${order.trackingNumber}</span>
            </div>
            <c:if test="${not empty order.estimatedDelivery}">
            <div class="detail-row">
                <span class="detail-label">Est. Delivery</span>
                <span class="detail-value">${order.estimatedDelivery}</span>
            </div>
            </c:if>
        </div>
        </c:if>

    </div>
</div>

<jsp:include page="/WEB-INF/views/jsp/admin/common/admin-footer.jsp"/>
