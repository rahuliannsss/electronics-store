<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Admin Dashboard" scope="request"/>
<jsp:include page="/WEB-INF/views/jsp/admin/common/admin-header.jsp"/>

<!-- ====== STAT CARDS ====== -->
<div class="row g-4 mb-4">
    <div class="col-6 col-xl-3">
        <div class="stat-card">
            <div class="stat-icon" style="background:#EFF6FF;color:#2563EB;"><i class="fas fa-dollar-sign"></i></div>
            <div class="stat-value">₹<fmt:formatNumber value="${totalRevenue}" type="number" maxFractionDigits="0"/></div>
            <div class="stat-label">Total Revenue</div>
        </div>
    </div>
    <div class="col-6 col-xl-3">
        <div class="stat-card">
            <div class="stat-icon" style="background:#FFF7ED;color:#F59E0B;"><i class="fas fa-shopping-bag"></i></div>
            <div class="stat-value">${totalOrders}</div>
            <div class="stat-label">Total Orders</div>
        </div>
    </div>
    <div class="col-6 col-xl-3">
        <div class="stat-card">
            <div class="stat-icon" style="background:#F0FDF4;color:#10B981;"><i class="fas fa-users"></i></div>
            <div class="stat-value">${totalCustomers}</div>
            <div class="stat-label">Customers</div>
        </div>
    </div>
    <div class="col-6 col-xl-3">
        <div class="stat-card">
            <div class="stat-icon" style="background:#FFF1F2;color:#F43F5E;"><i class="fas fa-box"></i></div>
            <div class="stat-value">${totalProducts}</div>
            <div class="stat-label">Products</div>
        </div>
    </div>
</div>

<!-- ====== QUICK STATS ROW ====== -->
<div class="row g-3 mb-4">
    <div class="col-md-6">
        <div style="background:#fff;border-radius:16px;padding:20px;box-shadow:0 2px 8px rgba(0,0,0,.06);">
            <h6 style="font-weight:700;margin-bottom:16px;"><i class="fas fa-clock me-2 text-warning"></i>Orders by Status</h6>
            <div style="display:grid;gap:8px;">
                <c:forEach var="status" items="${orderStatusCounts}">
                    <div class="d-flex justify-content-between align-items-center">
                        <span class="status-badge status-${status.key}">${status.key}</span>
                        <span style="font-weight:700;font-size:1rem;">${status.value}</span>
                    </div>
                </c:forEach>
            </div>
        </div>
    </div>
    <div class="col-md-6">
        <div style="background:#fff;border-radius:16px;padding:20px;box-shadow:0 2px 8px rgba(0,0,0,.06);">
            <h6 style="font-weight:700;margin-bottom:16px;"><i class="fas fa-bolt me-2" style="color:#F59E0B;"></i>Quick Actions</h6>
            <div class="d-flex flex-column gap-2">
                <a href="${pageContext.request.contextPath}/admin/products/new" class="btn btn-primary" style="border-radius:10px;font-weight:700;font-size:.875rem;">
                    <i class="fas fa-plus me-2"></i>Add New Product
                </a>
                <a href="${pageContext.request.contextPath}/admin/orders?status=PENDING" class="btn btn-outline-warning" style="border-radius:10px;font-weight:700;font-size:.875rem;">
                    <i class="fas fa-eye me-2"></i>View Pending Orders (${pendingOrders})
                </a>
                <a href="${pageContext.request.contextPath}/admin/customers" class="btn btn-outline-secondary" style="border-radius:10px;font-weight:700;font-size:.875rem;">
                    <i class="fas fa-users me-2"></i>Manage Customers
                </a>
            </div>
        </div>
    </div>
</div>

<!-- ====== RECENT ORDERS ====== -->
<div style="background:#fff;border-radius:16px;padding:20px;box-shadow:0 2px 8px rgba(0,0,0,.06);">
    <div class="d-flex justify-content-between align-items-center mb-3">
        <h6 style="font-weight:700;margin:0;"><i class="fas fa-history me-2 text-primary"></i>Recent Orders</h6>
        <a href="${pageContext.request.contextPath}/admin/orders" style="font-size:.85rem;color:#2563EB;">View All →</a>
    </div>
    <div class="table-responsive">
        <table class="table table-hover" style="font-size:.85rem;">
            <thead>
                <tr style="background:#F8FAFC;font-size:.75rem;text-transform:uppercase;letter-spacing:.5px;color:#94A3B8;">
                    <th>Order</th><th>Customer</th><th>Total</th><th>Status</th><th>Date</th><th></th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="order" items="${recentOrders}">
                    <tr>
                        <td style="font-weight:700;color:#2563EB;">#${order.orderCode}</td>
                        <td>${order.customerName}</td>
                        <td style="font-weight:700;">${order.formattedTotal}</td>
                        <td><span class="status-badge status-${order.orderStatus}">${order.orderStatusLabel}</span></td>
                        <td style="color:#64748B;">${order.placedAt}</td>
                        <td>
                            <a href="${pageContext.request.contextPath}/admin/orders/${order.orderCode}"
                               class="btn btn-sm" style="background:#EFF6FF;color:#2563EB;border-radius:6px;font-size:.75rem;">View</a>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty recentOrders}">
                    <tr><td colspan="6" class="text-center text-muted py-4">No orders found</td></tr>
                </c:if>
            </tbody>
        </table>
    </div>
</div>

<jsp:include page="/WEB-INF/views/jsp/admin/common/admin-footer.jsp"/>
