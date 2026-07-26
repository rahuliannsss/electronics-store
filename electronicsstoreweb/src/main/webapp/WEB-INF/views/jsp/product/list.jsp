<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="All Products" scope="request"/>
<c:set var="activePage" value="products" scope="request"/>
<jsp:include page="/WEB-INF/views/jsp/common/header.jsp"/>

<div class="container py-4">
    <!-- Breadcrumb -->
    <nav aria-label="breadcrumb" class="mb-3">
        <ol class="breadcrumb">
            <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/">Home</a></li>
            <li class="breadcrumb-item active">Products</li>
        </ol>
    </nav>

    <div class="row">
        <!-- ====== SIDEBAR FILTERS ====== -->
        <div class="col-lg-3 mb-4">
            <div class="filter-sidebar" id="filterSidebar" style="background:#fff;border-radius:16px;padding:20px;box-shadow:0 2px 8px rgba(0,0,0,.06);">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h5 style="font-weight:700;font-size:1rem;margin:0;color:#0F172A;">Filters</h5>
                    <a href="${pageContext.request.contextPath}/products" class="text-decoration-none" style="font-size:.8rem;color:#EF4444;">Reset All</a>
                </div>

                <form action="${pageContext.request.contextPath}/products" method="GET" id="filterForm">
                    <input type="hidden" name="sort" value="${sort}">

                    <!-- Category -->
                    <div class="filter-group mb-3">
                        <h6 class="filter-label">Category</h6>
                        <c:forEach var="cat" items="${categories}">
                            <label class="filter-check d-flex align-items-center gap-2 mb-1" style="cursor:pointer;font-size:.875rem;">
                                <input type="radio" name="category" value="${cat.slug}"
                                       ${filters['category'] == cat.slug ? 'checked' : ''} onchange="document.getElementById('filterForm').submit()">
                                <span>${cat.name} <span style="color:#94A3B8;">(${cat.productCount})</span></span>
                            </label>
                        </c:forEach>
                    </div>

                    <!-- Price Range -->
                    <div class="filter-group mb-3">
                        <h6 class="filter-label">Price Range</h6>
                        <div class="d-flex gap-2 align-items-center">
                            <input type="number" name="minPrice" placeholder="Min" value="${filters['minPrice']}"
                                   class="form-control form-control-sm" style="width:80px;">
                            <span style="color:#94A3B8;">–</span>
                            <input type="number" name="maxPrice" placeholder="Max" value="${filters['maxPrice']}"
                                   class="form-control form-control-sm" style="width:80px;">
                        </div>
                        <button type="submit" class="btn btn-sm mt-2" style="background:#2563EB;color:#fff;border-radius:8px;font-size:.8rem;">Apply</button>
                    </div>

                    <!-- RAM -->
                    <div class="filter-group mb-3">
                        <h6 class="filter-label">RAM</h6>
                        <c:forEach var="ram" items="${['4GB','8GB','16GB','32GB']}">
                            <label class="filter-check d-flex align-items-center gap-2 mb-1" style="cursor:pointer;font-size:.875rem;">
                                <input type="checkbox" name="ram" value="${ram}"
                                       ${filters['ram'] == ram ? 'checked' : ''} onchange="document.getElementById('filterForm').submit()">
                                <span>${ram}</span>
                            </label>
                        </c:forEach>
                    </div>

                    <!-- Storage -->
                    <div class="filter-group mb-3">
                        <h6 class="filter-label">Storage</h6>
                        <c:forEach var="st" items="${['128GB','256GB','512GB','1TB']}">
                            <label class="filter-check d-flex align-items-center gap-2 mb-1" style="cursor:pointer;font-size:.875rem;">
                                <input type="checkbox" name="storage" value="${st}"
                                       ${filters['storage'] == st ? 'checked' : ''} onchange="document.getElementById('filterForm').submit()">
                                <span>${st}</span>
                            </label>
                        </c:forEach>
                    </div>

                    <!-- Rating -->
                    <div class="filter-group mb-3">
                        <h6 class="filter-label">Minimum Rating</h6>
                        <label class="filter-check d-flex align-items-center gap-2 mb-1" style="cursor:pointer;font-size:.875rem;">
                            <input type="radio" name="rating" value="4" ${filters['rating'] == '4' ? 'checked' : ''} onchange="document.getElementById('filterForm').submit()">
                            <span>⭐⭐⭐⭐ 4&amp;+ Stars</span>
                        </label>
                        <label class="filter-check d-flex align-items-center gap-2 mb-1" style="cursor:pointer;font-size:.875rem;">
                            <input type="radio" name="rating" value="3" ${filters['rating'] == '3' ? 'checked' : ''} onchange="document.getElementById('filterForm').submit()">
                            <span>⭐⭐⭐ 3&amp;+ Stars</span>
                        </label>
                    </div>

                    <!-- Availability -->
                    <div class="filter-group mb-3">
                        <h6 class="filter-label">Availability</h6>
                        <label class="filter-check d-flex align-items-center gap-2 mb-1" style="cursor:pointer;font-size:.875rem;">
                            <input type="checkbox" name="availability" value="in_stock"
                                   ${filters['availability'] == 'in_stock' ? 'checked' : ''} onchange="document.getElementById('filterForm').submit()">
                            <span>In Stock Only</span>
                        </label>
                    </div>
                </form>
            </div>
        </div>

        <!-- ====== PRODUCT GRID ====== -->
        <div class="col-lg-9">
            <!-- Sort bar -->
            <div class="d-flex justify-content-between align-items-center mb-3 flex-wrap gap-2">
                <div>
                    <span style="font-size:.9rem;color:#64748B;">${totalElements} products found</span>
                    <c:if test="${not empty filters['category']}">
                        <span class="filter-chip ms-2">${filters['category']} <a href="${pageContext.request.contextPath}/products" style="color:inherit;margin-left:4px;">&times;</a></span>
                    </c:if>
                </div>
                <form action="${pageContext.request.contextPath}/products" method="GET" id="sortForm">
                    <c:forEach var="e" items="${filters}">
                        <c:if test="${e.key != 'sort'}">
                            <input type="hidden" name="${e.key}" value="${e.value}">
                        </c:if>
                    </c:forEach>
                    <select name="sort" onchange="document.getElementById('sortForm').submit()"
                            class="form-select form-select-sm" style="width:auto;font-size:.875rem;">
                        <option value="" ${empty sort ? 'selected' : ''}>Featured</option>
                        <option value="price_asc" ${sort == 'price_asc' ? 'selected' : ''}>Price: Low to High</option>
                        <option value="price_desc" ${sort == 'price_desc' ? 'selected' : ''}>Price: High to Low</option>
                        <option value="newest" ${sort == 'newest' ? 'selected' : ''}>Newest First</option>
                        <option value="rating" ${sort == 'rating' ? 'selected' : ''}>Best Rating</option>
                    </select>
                </form>
            </div>

            <!-- Products Grid -->
            <c:choose>
                <c:when test="${not empty products.content}">
                    <div class="product-grid">
                        <c:forEach var="product" items="${products.content}">
                            <c:set var="product" value="${product}" scope="request"/>
                            <jsp:include page="/WEB-INF/views/jsp/product/product-card.jsp"/>
                        </c:forEach>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="text-center py-5">
                        <i class="fas fa-search fa-4x text-muted mb-3"></i>
                        <h4 style="color:#64748B;">No products found</h4>
                        <p style="color:#94A3B8;">Try adjusting your filters or <a href="${pageContext.request.contextPath}/products">clear all filters</a></p>
                    </div>
                </c:otherwise>
            </c:choose>

            <!-- Pagination -->
            <c:if test="${totalPages > 1}">
                <nav class="mt-4">
                    <ul class="pagination justify-content-center">
                        <c:if test="${currentPage > 0}">
                            <li class="page-item">
                                <a class="page-link" href="?page=${currentPage - 1}&sort=${sort}"><i class="fas fa-chevron-left"></i></a>
                            </li>
                        </c:if>
                        <c:forEach begin="0" end="${totalPages - 1}" var="p">
                            <c:if test="${p >= currentPage - 2 and p <= currentPage + 2}">
                                <li class="page-item ${p == currentPage ? 'active' : ''}">
                                    <a class="page-link" href="?page=${p}&sort=${sort}">${p + 1}</a>
                                </li>
                            </c:if>
                        </c:forEach>
                        <c:if test="${currentPage < totalPages - 1}">
                            <li class="page-item">
                                <a class="page-link" href="?page=${currentPage + 1}&sort=${sort}"><i class="fas fa-chevron-right"></i></a>
                            </li>
                        </c:if>
                    </ul>
                </nav>
            </c:if>
        </div>
    </div>
</div>

<jsp:include page="/WEB-INF/views/jsp/common/footer.jsp"/>
