<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Order Details #${order.orderCode}" scope="request"/>
<jsp:include page="/WEB-INF/views/jsp/common/header.jsp"/>

<main style="background:#F1F5F9;min-height:100vh;padding:40px 0;">
    <div class="container-fluid" style="max-width: 1400px;">
        <div class="row gx-4">
            <!-- Sidebar -->
            <jsp:include page="/WEB-INF/views/jsp/admin/sidebar.jsp"/>

            <!-- Main Content -->
            <div class="col-lg-9 col-xl-10">
                <div class="d-flex align-items-center justify-content-between mb-4">
                    <div>
                        <a href="${pageContext.request.contextPath}/admin/orders" class="text-decoration-none text-muted mb-2 d-inline-block">
                            <i class="fas fa-arrow-left me-1"></i> Back to Orders
                        </a>
                        <h3 class="fw-bold text-dark mb-0">Order #${order.orderCode}</h3>
                    </div>
                    <div>
                        <span class="badge ${order.orderStatus == 'PENDING' ? 'bg-warning' : (order.orderStatus == 'DELIVERED' ? 'bg-success' : 'bg-primary')}" style="font-size: 0.9rem; padding: 10px 15px;">
                            ${order.orderStatusLabel}
                        </span>
                    </div>
                </div>

                <div class="row">
                    <div class="col-lg-8">
                        <div class="card border-0 shadow-sm rounded-4 mb-4">
                            <div class="card-header bg-white border-bottom-0 pt-4 pb-0 px-4">
                                <h5 class="fw-bold mb-0">Order Items</h5>
                            </div>
                            <div class="card-body p-4">
                                <div class="table-responsive">
                                    <table class="table align-middle">
                                        <thead class="text-muted" style="font-size:0.85rem;">
                                            <tr>
                                                <th>PRODUCT</th>
                                                <th>PRICE</th>
                                                <th>QTY</th>
                                                <th class="text-end">TOTAL</th>
                                            </tr>
                                        </thead>
                                        <tbody class="border-top-0">
                                            <c:forEach var="entry" items="${order.entries}">
                                                <tr>
                                                    <td>
                                                        <div class="d-flex align-items-center">
                                                            <div style="width:50px;height:50px;background:#f8f9fa;border-radius:10px;overflow:hidden;margin-right:15px;">
                                                                <img src="${empty entry.productImageUrl ? 'https://via.placeholder.com/50' : entry.productImageUrl}" alt="${entry.productName}" class="img-fluid" style="object-fit:cover;width:100%;height:100%;">
                                                            </div>
                                                            <div>
                                                                <h6 class="mb-0 fw-bold text-dark">${entry.productName}</h6>
                                                                <small class="text-muted">Slug: ${entry.productSlug}</small>
                                                            </div>
                                                        </div>
                                                    </td>
                                                    <td>₹${entry.formattedUnitPrice}</td>
                                                    <td>${entry.quantity}</td>
                                                    <td class="text-end fw-bold">₹${entry.formattedTotal}</td>
                                                </tr>
                                            </c:forEach>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>
                    </div>
                    
                    <div class="col-lg-4">
                        <div class="card border-0 shadow-sm rounded-4 mb-4">
                            <div class="card-body p-4">
                                <h5 class="fw-bold mb-3">Customer Details</h5>
                                <p class="mb-1"><i class="fas fa-user text-muted me-2"></i> ${order.customerName}</p>
                                <p class="mb-0"><i class="fas fa-envelope text-muted me-2"></i> ${order.customerEmail}</p>
                            </div>
                        </div>

                        <div class="card border-0 shadow-sm rounded-4 mb-4">
                            <div class="card-body p-4">
                                <h5 class="fw-bold mb-3">Shipping Address</h5>
                                <p class="mb-0 text-muted">${order.shippingAddress.formattedAddress}</p>
                                <p class="mb-0 text-muted mt-2"><i class="fas fa-phone me-1"></i> ${order.shippingAddress.phone}</p>
                            </div>
                        </div>

                        <div class="card border-0 shadow-sm rounded-4 mb-4">
                            <div class="card-body p-4">
                                <h5 class="fw-bold mb-3">Payment Info</h5>
                                <div class="d-flex justify-content-between mb-2">
                                    <span class="text-muted">Method</span>
                                    <span class="fw-bold">${order.paymentMethodLabel}</span>
                                </div>
                                <div class="d-flex justify-content-between mb-2">
                                    <span class="text-muted">Status</span>
                                    <span class="badge ${order.paymentStatus == 'PAID' ? 'bg-success' : 'bg-warning'}">${order.paymentStatus}</span>
                                </div>
                                <c:if test="${not empty order.razorpayPaymentId}">
                                    <div class="d-flex justify-content-between mb-2">
                                        <span class="text-muted">Razorpay ID</span>
                                        <small class="fw-bold">${order.razorpayPaymentId}</small>
                                    </div>
                                </c:if>
                            </div>
                        </div>
                        
                        <div class="card border-0 shadow-sm rounded-4">
                            <div class="card-body p-4">
                                <h5 class="fw-bold mb-3">Order Summary</h5>
                                <div class="d-flex justify-content-between mb-2">
                                    <span class="text-muted">Subtotal</span>
                                    <span>₹${order.subtotal}</span>
                                </div>
                                <div class="d-flex justify-content-between mb-2">
                                    <span class="text-muted">Shipping</span>
                                    <span>₹${order.shippingCharges}</span>
                                </div>
                                <div class="d-flex justify-content-between mb-2">
                                    <span class="text-muted">Discount</span>
                                    <span class="text-success">-₹${order.discountAmount}</span>
                                </div>
                                <hr>
                                <div class="d-flex justify-content-between">
                                    <span class="fw-bold">Total</span>
                                    <span class="fw-bold text-primary" style="font-size: 1.2rem;">₹${order.formattedTotal}</span>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</main>

<jsp:include page="/WEB-INF/views/jsp/common/footer.jsp"/>
