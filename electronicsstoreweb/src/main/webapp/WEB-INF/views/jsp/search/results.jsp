<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Search: ${keyword}" scope="request"/>
<jsp:include page="/WEB-INF/views/jsp/common/header.jsp"/>

<div class="container py-4">
    <!-- Search Header -->
    <div class="mb-4">
        <h1 style="font-size:1.5rem;font-weight:700;">
            Search results for: <span style="color:#2563EB;">"${keyword}"</span>
        </h1>
        <p style="color:#64748B;">${totalResults} products found</p>
    </div>

    <!-- Sort bar -->
    <div class="d-flex justify-content-end mb-3">
        <form action="${pageContext.request.contextPath}/search" method="GET" id="sortForm">
            <input type="hidden" name="q" value="${keyword}">
            <select name="sort" onchange="document.getElementById('sortForm').submit()"
                    class="form-select form-select-sm" style="width:auto;">
                <option value="">Most Relevant</option>
                <option value="price_asc">Price: Low to High</option>
                <option value="price_desc">Price: High to Low</option>
                <option value="newest">Newest</option>
                <option value="rating">Best Rating</option>
            </select>
        </form>
    </div>

    <!-- Results Grid -->
    <c:choose>
        <c:when test="${not empty searchResults.content}">
            <div class="product-grid">
                <c:forEach var="product" items="${searchResults.content}">
                    <c:set var="product" value="${product}" scope="request"/>
                    <jsp:include page="/WEB-INF/views/jsp/product/product-card.jsp"/>
                </c:forEach>
            </div>
        </c:when>
        <c:otherwise>
            <div class="text-center py-5">
                <i class="fas fa-search fa-4x text-muted mb-3"></i>
                <h4 style="color:#64748B;">No products found for "${keyword}"</h4>
                <p style="color:#94A3B8;">Try searching with different keywords or browse our categories.</p>
                <div class="d-flex justify-content-center gap-2 mt-3 flex-wrap">
                    <a href="${pageContext.request.contextPath}/products/category/laptops" class="btn btn-outline">Laptops</a>
                    <a href="${pageContext.request.contextPath}/products/category/smartphones" class="btn btn-outline">Smartphones</a>
                    <a href="${pageContext.request.contextPath}/products/category/televisions" class="btn btn-outline">TVs</a>
                    <a href="${pageContext.request.contextPath}/products/category/audio" class="btn btn-outline">Audio</a>
                </div>
            </div>
        </c:otherwise>
    </c:choose>

    <!-- Pagination -->
    <c:if test="${totalPages > 1}">
        <nav class="mt-4">
            <ul class="pagination justify-content-center">
                <c:if test="${currentPage > 0}">
                    <li class="page-item"><a class="page-link" href="?q=${keyword}&page=${currentPage-1}">Prev</a></li>
                </c:if>
                <c:forEach begin="0" end="${totalPages - 1}" var="p">
                    <c:if test="${p >= currentPage - 2 and p <= currentPage + 2}">
                        <li class="page-item ${p == currentPage ? 'active' : ''}">
                            <a class="page-link" href="?q=${keyword}&page=${p}">${p+1}</a>
                        </li>
                    </c:if>
                </c:forEach>
                <c:if test="${currentPage < totalPages - 1}">
                    <li class="page-item"><a class="page-link" href="?q=${keyword}&page=${currentPage+1}">Next</a></li>
                </c:if>
            </ul>
        </nav>
    </c:if>
</div>

<jsp:include page="/WEB-INF/views/jsp/common/footer.jsp"/>
