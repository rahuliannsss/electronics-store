<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Manage Orders" scope="request"/>
<jsp:include page="/WEB-INF/views/jsp/admin/common/admin-header.jsp"/>

<div class="d-flex justify-content-between align-items-center mb-4 flex-wrap gap-2">
    <div>
        <h5 style="font-weight:700;margin:0;">Orders Management</h5>
        <p style="color:#64748B;font-size:.85rem;margin:0;">${totalOrders} total orders</p>
    </div>
</div>

<!-- Filter Bar -->
<div style="background:#fff;border-radius:14px;padding:16px;margin-bottom:20px;box-shadow:0 2px 8px rgba(0,0,0,.06);">
    <form class="d-flex gap-3 flex-wrap" action="${pageContext.request.contextPath}/admin/orders" method="GET">
        <input type="text" name="search" placeholder="Search order code..." value="${search}"
               class="form-control" style="max-width:250px;border-radius:10px;">
        <select name="status" class="form-select" style="max-width:180px;border-radius:10px;" onchange="this.form.submit()">
            <option value="">All Status</option>
            <c:forEach var="s" items="${['PENDING','CONFIRMED','PROCESSING','SHIPPED','DELIVERED','CANCELLED','RETURNED']}">
                <option value="${s}" ${s == selectedStatus ? 'selected' : ''}>${s}</option>
            </c:forEach>
        </select>
        <button type="submit" class="btn btn-primary" style="border-radius:10px;">Filter</button>
        <a href="${pageContext.request.contextPath}/admin/orders" class="btn btn-outline" style="border-radius:10px;">Reset</a>
    </form>
</div>

<div style="background:#fff;border-radius:16px;padding:20px;box-shadow:0 2px 8px rgba(0,0,0,.06);">
    <div class="table-responsive">
        <table class="table table-hover align-middle" style="font-size:.875rem;">
            <thead>
                <tr style="font-size:.75rem;text-transform:uppercase;letter-spacing:.5px;color:#94A3B8;background:#F8FAFC;">
                    <th>Order</th><th>Customer</th><th>Items</th><th>Total</th><th>Payment</th><th>Status</th><th>Date</th><th>Actions</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="order" items="${orders.content}">
                    <tr>
                        <td><span style="font-weight:800;color:#2563EB;">#${order.orderCode}</span></td>
                        <td>
                            <p style="margin:0;font-weight:600;">${order.customerName}</p>
                            <p style="margin:0;font-size:.75rem;color:#94A3B8;">${order.customerEmail}</p>
                        </td>
                        <td style="color:#64748B;">${order.entries.size()} item(s)</td>
                        <td style="font-weight:700;">${order.formattedTotal}</td>
                        <td>
                            <span style="background:${order.paymentStatus == 'PAID' ? '#D1FAE5' : '#FEF3C7'};color:${order.paymentStatus == 'PAID' ? '#065F46' : '#92400E'};padding:2px 8px;border-radius:4px;font-size:.75rem;font-weight:700;">${order.paymentStatus}</span>
                        </td>
                        <td><span class="status-badge status-${order.orderStatus}">${order.orderStatusLabel}</span></td>
                        <td style="color:#64748B;font-size:.8rem;">${order.placedAt}</td>
                        <td>
                            <div class="d-flex gap-1">
                                <a href="${pageContext.request.contextPath}/admin/orders/${order.orderCode}"
                                   class="btn btn-sm" style="background:#EFF6FF;color:#2563EB;border-radius:6px;">
                                    <i class="fas fa-eye"></i>
                                </a>
                                <div class="dropdown">
                                    <button class="btn btn-sm dropdown-toggle" style="background:#F1F5F9;border-radius:6px;border:none;font-size:.75rem;" type="button" data-bs-toggle="dropdown">
                                        Status
                                    </button>
                                    <ul class="dropdown-menu">
                                        <c:forEach var="s" items="${['CONFIRMED','PROCESSING','SHIPPED','DELIVERED','CANCELLED']}">
                                            <li>
                                                <form action="${pageContext.request.contextPath}/admin/orders/${order.orderCode}/status" method="POST">
                                                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                                    <input type="hidden" name="status" value="${s}">
                                                    <button type="submit" class="dropdown-item" style="font-size:.825rem;">${s}</button>
                                                </form>
                                            </li>
                                        </c:forEach>
                                    </ul>
                                </div>
                            </div>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty orders.content}">
                    <tr><td colspan="8" class="text-center text-muted py-4">No orders found</td></tr>
                </c:if>
            </tbody>
        </table>
    </div>

    <c:if test="${orders.totalPages > 1}">
        <nav>
            <ul class="pagination justify-content-end mb-0">
                <c:forEach begin="0" end="${orders.totalPages - 1}" var="p">
                    <li class="page-item ${p == orders.number ? 'active' : ''}">
                        <a class="page-link" href="?page=${p}&status=${selectedStatus}">${p+1}</a>
                    </li>
                </c:forEach>
            </ul>
        </nav>
    </c:if>
</div>

<jsp:include page="/WEB-INF/views/jsp/admin/common/admin-footer.jsp"/>
