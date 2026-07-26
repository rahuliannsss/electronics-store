<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="My Wishlist" scope="request"/>
<jsp:include page="/WEB-INF/views/jsp/common/header.jsp"/>

<div class="container py-4">
    <div class="d-flex justify-content-between align-items-center mb-4">
        <div>
            <h1 style="font-size:1.75rem;font-weight:800;">My Wishlist</h1>
            <p style="color:#64748B;margin:0;">${wishlistCount} item${wishlistCount != 1 ? 's' : ''}</p>
        </div>
        <a href="${pageContext.request.contextPath}/products" class="btn btn-outline">
            <i class="fas fa-shopping-bag me-2"></i>Continue Shopping
        </a>
    </div>

    <c:choose>
        <c:when test="${empty wishlistProducts}">
            <div class="text-center py-5">
                <div style="font-size:5rem;margin-bottom:16px;">💔</div>
                <h3 style="font-weight:700;color:#0F172A;">Your wishlist is empty</h3>
                <p style="color:#64748B;">Save items you love to your wishlist and come back to them anytime.</p>
                <a href="${pageContext.request.contextPath}/products" class="btn btn-primary mt-3" style="background:#2563EB;border:none;border-radius:12px;padding:12px 28px;font-weight:700;">
                    <i class="fas fa-shopping-bag me-2"></i>Browse Products
                </a>
            </div>
        </c:when>
        <c:otherwise>
            <!-- Actions bar -->
            <div class="d-flex gap-2 mb-3 flex-wrap">
                <button onclick="moveAllToCart()" class="btn btn-sm" style="background:#2563EB;color:#fff;border-radius:8px;">
                    <i class="fas fa-cart-plus me-1"></i>Move All to Cart
                </button>
                <button onclick="clearWishlist()" class="btn btn-sm btn-outline-danger" style="border-radius:8px;">
                    <i class="fas fa-trash me-1"></i>Clear Wishlist
                </button>
            </div>

            <div class="product-grid">
                <c:forEach var="product" items="${wishlistProducts}">
                    <div class="product-card position-relative">
                        <!-- Remove button -->
                        <button onclick="removeFromWishlist(${product.id})" id="removeWish-${product.id}"
                                style="position:absolute;top:10px;right:10px;z-index:10;width:30px;height:30px;background:#FFF1F2;border:none;border-radius:50%;cursor:pointer;display:flex;align-items:center;justify-content:center;color:#F43F5E;font-size:.8rem;transition:background .2s;"
                                title="Remove from wishlist">
                            <i class="fas fa-times"></i>
                        </button>
                        <div class="product-image-wrap">
                            <a href="${pageContext.request.contextPath}/product/${product.slug}">
                                <img src="${not empty product.mainImageUrl ? product.mainImageUrl : pageContext.request.contextPath.concat('/resources/images/no-image.png')}"
                                     alt="${product.name}" class="product-image" loading="lazy">
                            </a>
                            <c:if test="${product.discountPercent > 0}">
                                <div class="product-badges"><span class="badge-sale">${product.discountPercent}% OFF</span></div>
                            </c:if>
                        </div>
                        <div class="product-info">
                            <div class="product-brand">${product.brandName}</div>
                            <a href="${pageContext.request.contextPath}/product/${product.slug}" class="text-decoration-none">
                                <h3 class="product-title">${product.name}</h3>
                            </a>
                            <div class="product-rating">
                                <c:forEach begin="1" end="5" var="s">
                                    <i class="fa${s <= product.averageRating ? 's' : 'r'} fa-star" style="color:#F59E0B;font-size:.8rem;"></i>
                                </c:forEach>
                                <span class="rating-count">(${product.totalRatings})</span>
                            </div>
                            <div class="product-price">
                                <span class="price-sale">${product.formattedPrice}</span>
                                <c:if test="${not empty product.formattedOriginalPrice}">
                                    <span class="price-original">${product.formattedOriginalPrice}</span>
                                </c:if>
                            </div>
                            <div class="d-flex gap-2 mt-2">
                                <c:choose>
                                    <c:when test="${product.inStock}">
                                        <button onclick="moveWishToCart(${product.id})" class="btn-add-cart" style="flex:1;font-size:.82rem;padding:10px;">
                                            <i class="fas fa-cart-plus"></i> Move to Cart
                                        </button>
                                    </c:when>
                                    <c:otherwise>
                                        <button disabled class="btn-add-cart" style="flex:1;background:#94A3B8;cursor:not-allowed;font-size:.82rem;padding:10px;">Out of Stock</button>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<script>
function removeFromWishlist(productId) {
    fetch('${pageContext.request.contextPath}/wishlist/remove', {
        method: 'POST', headers: {'Content-Type': 'application/x-www-form-urlencoded', '${_csrf.headerName}': '${_csrf.token}'},
        body: 'productId=' + productId
    }).then(r => r.json()).then(data => {
        if (data.success) { location.reload(); }
        else { showToast(data.message || 'Error', 'error'); }
    });
}
function moveWishToCart(productId) {
    fetch('${pageContext.request.contextPath}/wishlist/move-to-cart', {
        method: 'POST', headers: {'Content-Type': 'application/x-www-form-urlencoded', '${_csrf.headerName}': '${_csrf.token}'},
        body: 'productId=' + productId + '&quantity=1'
    }).then(r => r.json()).then(data => {
        if (data.success) { showToast('Moved to cart!', 'success'); location.reload(); }
        else { showToast(data.message || 'Error', 'error'); }
    });
}
function moveAllToCart() { showToast('Feature coming soon!', 'info'); }
function clearWishlist() { showToast('Feature coming soon!', 'info'); }
</script>

<jsp:include page="/WEB-INF/views/jsp/common/footer.jsp"/>
