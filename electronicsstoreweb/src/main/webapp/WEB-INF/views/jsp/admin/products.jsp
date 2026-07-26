<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Manage Products" scope="request"/>
<jsp:include page="/WEB-INF/views/jsp/admin/common/admin-header.jsp"/>

<div class="d-flex justify-content-between align-items-center mb-4 flex-wrap gap-2">
    <div>
        <h5 style="font-weight:700;margin:0;">Products Management</h5>
        <p style="color:#64748B;font-size:.85rem;margin:0;">${totalProducts} total products</p>
    </div>
    <a href="${pageContext.request.contextPath}/admin/products/new" class="btn btn-primary" style="border-radius:10px;font-weight:700;">
        <i class="fas fa-plus me-2"></i>Add Product
    </a>
</div>

<!-- Search/Filter Bar -->
<div style="background:#fff;border-radius:14px;padding:16px;margin-bottom:20px;box-shadow:0 2px 8px rgba(0,0,0,.06);">
    <form action="${pageContext.request.contextPath}/admin/products" method="GET" class="d-flex gap-3 flex-wrap">
        <input type="text" name="search" placeholder="Search products..." value="${search}"
               class="form-control" style="max-width:300px;border-radius:10px;">
        <select name="category" class="form-select" style="max-width:200px;border-radius:10px;">
            <option value="">All Categories</option>
            <c:forEach var="cat" items="${categories}">
                <option value="${cat.id}" ${cat.id == selectedCategory ? 'selected' : ''}>${cat.name}</option>
            </c:forEach>
        </select>
        <select name="status" class="form-select" style="max-width:160px;border-radius:10px;">
            <option value="">All Status</option>
            <option value="active">Active</option>
            <option value="inactive">Inactive</option>
        </select>
        <button type="submit" class="btn btn-primary" style="border-radius:10px;">Search</button>
        <a href="${pageContext.request.contextPath}/admin/products" class="btn btn-outline" style="border-radius:10px;">Reset</a>
    </form>
</div>

<!-- Products Table -->
<div style="background:#fff;border-radius:16px;padding:20px;box-shadow:0 2px 8px rgba(0,0,0,.06);">
    <div class="table-responsive">
        <table class="table table-hover align-middle" style="font-size:.875rem;">
            <thead>
                <tr style="font-size:.75rem;text-transform:uppercase;letter-spacing:.5px;color:#94A3B8;background:#F8FAFC;">
                    <th>Product</th><th>SKU</th><th>Category</th><th>Price</th><th>Stock</th><th>Status</th><th>Rating</th><th>Actions</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="product" items="${products.content}">
                    <tr>
                        <td>
                            <div class="d-flex align-items-center gap-3">
                                <img src="${not empty product.mainImageUrl ? product.mainImageUrl : pageContext.request.contextPath.concat('/resources/images/no-image.png')}"
                                     alt="${product.name}" style="width:48px;height:48px;object-fit:contain;border-radius:8px;background:#F8FAFC;padding:4px;">
                                <div>
                                    <p style="font-weight:700;margin:0;font-size:.875rem;">${product.name}</p>
                                    <p style="color:#94A3B8;font-size:.75rem;margin:0;">${product.brandName}</p>
                                </div>
                            </div>
                        </td>
                        <td style="font-family:monospace;font-size:.8rem;color:#64748B;">${product.sku}</td>
                        <td>${product.categoryName}</td>
                        <td>
                            <span style="font-weight:700;">${product.formattedPrice}</span>
                            <c:if test="${not empty product.formattedOriginalPrice}">
                                <br><span style="text-decoration:line-through;color:#94A3B8;font-size:.75rem;">${product.formattedOriginalPrice}</span>
                            </c:if>
                        </td>
                        <td>
                            <c:choose>
                                <c:when test="${product.stockStatus == 'OUT_OF_STOCK'}">
                                    <span class="status-badge" style="background:#FEE2E2;color:#991B1B;">Out</span>
                                </c:when>
                                <c:when test="${product.stockStatus == 'LOW_STOCK'}">
                                    <span class="status-badge" style="background:#FEF3C7;color:#92400E;">${product.availableQuantity} left</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="status-badge" style="background:#D1FAE5;color:#065F46;">${product.availableQuantity}</span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td>
                            <span class="status-badge ${product.active ? '' : ''}"
                                  style="background:${product.active ? '#D1FAE5' : '#FEE2E2'};color:${product.active ? '#065F46' : '#991B1B'};">
                                ${product.active ? 'Active' : 'Inactive'}
                            </span>
                        </td>
                        <td style="color:#F59E0B;font-weight:700;">${product.formattedRating} ★</td>
                        <td>
                            <div class="d-flex gap-1">
                                <a href="${pageContext.request.contextPath}/admin/products/${product.id}/edit"
                                   class="btn btn-sm" style="background:#EFF6FF;color:#2563EB;border-radius:6px;">
                                    <i class="fas fa-edit"></i>
                                </a>
                                <a href="${pageContext.request.contextPath}/product/${product.slug}" target="_blank"
                                   class="btn btn-sm" style="background:#F0FDF4;color:#10B981;border-radius:6px;">
                                    <i class="fas fa-eye"></i>
                                </a>
                                <form action="${pageContext.request.contextPath}/admin/products/${product.id}/delete" method="POST" class="d-inline">
                                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                    <button type="submit" class="btn btn-sm" style="background:#FEE2E2;color:#991B1B;border-radius:6px;"
                                            onclick="return confirm('Delete ${product.name}?')">
                                        <i class="fas fa-trash"></i>
                                    </button>
                                </form>
                            </div>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty products.content}">
                    <tr><td colspan="8" class="text-center text-muted py-4">No products found</td></tr>
                </c:if>
            </tbody>
        </table>
    </div>

    <!-- Pagination -->
    <c:if test="${products.totalPages > 1}">
        <nav>
            <ul class="pagination justify-content-end mb-0">
                <c:forEach begin="0" end="${products.totalPages - 1}" var="p">
                    <li class="page-item ${p == products.number ? 'active' : ''}">
                        <a class="page-link" href="?page=${p}&search=${search}">${p+1}</a>
                    </li>
                </c:forEach>
            </ul>
        </nav>
    </c:if>
</div>

<jsp:include page="/WEB-INF/views/jsp/admin/common/admin-footer.jsp"/>
