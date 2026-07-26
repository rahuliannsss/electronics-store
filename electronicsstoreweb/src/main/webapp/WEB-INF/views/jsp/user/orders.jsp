<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="My Orders" scope="request"/>
<jsp:include page="/WEB-INF/views/jsp/common/header.jsp"/>

<div class="container py-4">
    <div class="d-flex justify-content-between align-items-center mb-4">
        <h1 style="font-size:1.75rem;font-weight:800;">My Orders</h1>
    </div>

    <c:choose>
        <c:when test="${empty orders.content}">
            <div class="text-center py-5">
                <div style="font-size:5rem;margin-bottom:16px;">📦</div>
                <h3 style="font-weight:700;">No orders yet</h3>
                <p style="color:#64748B;">When you place orders, they'll appear here.</p>
                <a href="${pageContext.request.contextPath}/products" class="btn btn-primary mt-2" style="background:#2563EB;border:none;border-radius:12px;padding:12px 28px;font-weight:700;">
                    Start Shopping
                </a>
            </div>
        </c:when>
        <c:otherwise>
            <c:forEach var="order" items="${orders.content}">
                <div style="background:#fff;border-radius:16px;padding:20px;box-shadow:0 2px 8px rgba(0,0,0,.06);margin-bottom:16px;border:1px solid #E2E8F0;">
                    <!-- Order Header -->
                    <div class="d-flex justify-content-between align-items-start flex-wrap gap-2 mb-3">
                        <div>
                            <span style="font-size:.75rem;color:#64748B;font-weight:600;text-transform:uppercase;">Order</span>
                            <a href="${pageContext.request.contextPath}/orders/${order.orderCode}" style="display:block;font-size:1rem;font-weight:800;color:#2563EB;text-decoration:none;">
                                #${order.orderCode}
                            </a>
                            <span style="font-size:.8rem;color:#94A3B8;">${order.placedAt}</span>
                        </div>
                        <div class="d-flex gap-2 align-items-center">
                            <span class="status-badge status-${order.orderStatus}">${order.orderStatusLabel}</span>
                            <span style="font-size:1.1rem;font-weight:800;color:#0F172A;">${order.formattedTotal}</span>
                        </div>
                    </div>

                    <!-- Order Items Preview -->
                    <div class="d-flex gap-3 flex-wrap mb-3">
                        <c:forEach var="entry" items="${order.entries}" varStatus="st">
                            <c:if test="${st.index < 3}">
                                <div class="d-flex align-items-center gap-2" style="background:#F8FAFC;border-radius:10px;padding:8px 12px;flex:1;min-width:200px;">
                                    <c:if test="${not empty entry.productImageUrl}">
                                        <img src="${entry.productImageUrl}" alt="${entry.productName}"
                                             style="width:40px;height:40px;object-fit:contain;border-radius:6px;">
                                    </c:if>
                                    <div style="flex:1;min-width:0;">
                                        <p style="font-size:.8rem;font-weight:700;margin:0;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;">${entry.productName}</p>
                                        <p style="font-size:.75rem;color:#64748B;margin:0;">Qty: ${entry.quantity} × ${entry.formattedUnitPrice}</p>
                                    </div>
                                </div>
                            </c:if>
                        </c:forEach>
                        <c:if test="${order.entries.size() > 3}">
                            <div style="background:#F8FAFC;border-radius:10px;padding:8px 12px;display:flex;align-items:center;color:#64748B;font-size:.8rem;">
                                +${order.entries.size() - 3} more
                            </div>
                        </c:if>
                    </div>

                    <!-- Actions -->
                    <div class="d-flex gap-2 justify-content-end flex-wrap">
                        <a href="${pageContext.request.contextPath}/orders/${order.orderCode}" class="btn btn-sm btn-outline" style="border-radius:8px;font-size:.8rem;">
                            View Details
                        </a>
                        <c:if test="${order.cancellable}">
                            <form action="${pageContext.request.contextPath}/orders/${order.orderCode}/cancel" method="POST" class="d-inline">
                                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                <button type="submit" class="btn btn-sm" style="background:#FEE2E2;color:#991B1B;border-radius:8px;font-size:.8rem;border:none;"
                                        onclick="return confirm('Cancel order ${order.orderCode}?')">
                                    Cancel Order
                                </button>
                            </form>
                        </c:if>
                        <c:if test="${not empty order.trackingNumber}">
                            <span class="btn btn-sm" style="background:#F0FDF4;color:#065F46;border-radius:8px;font-size:.8rem;cursor:default;">
                                <i class="fas fa-truck me-1"></i>Track: ${order.trackingNumber}
                            </span>
                        </c:if>
                    </div>
                </div>
            </c:forEach>

            <!-- Pagination -->
            <c:if test="${orders.totalPages > 1}">
                <nav>
                    <ul class="pagination justify-content-center">
                        <c:forEach begin="0" end="${orders.totalPages - 1}" var="p">
                            <li class="page-item ${p == orders.number ? 'active' : ''}">
                                <a class="page-link" href="?page=${p}">${p+1}</a>
                            </li>
                        </c:forEach>
                    </ul>
                </nav>
            </c:if>
        </c:otherwise>
    </c:choose>
</div>

<jsp:include page="/WEB-INF/views/jsp/common/footer.jsp"/>
