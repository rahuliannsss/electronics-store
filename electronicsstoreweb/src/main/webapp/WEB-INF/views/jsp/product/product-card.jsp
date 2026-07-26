<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%-- Reusable product card fragment. Set ${product} in request scope before including. --%>
<div class="product-card animate-on-scroll">
    <div class="product-image-wrap">
        <a href="${pageContext.request.contextPath}/product/${product.slug}">
            <img src="${not empty product.mainImageUrl ? product.mainImageUrl : pageContext.request.contextPath.concat('/resources/images/no-image.png')}"
                 alt="${product.name}" class="product-image" loading="lazy">
        </a>
        <div class="product-badges">
            <c:if test="${not empty product.createdAt}">
                <span class="badge-new">NEW</span>
            </c:if>
            <c:if test="${product.discountPercent > 0}">
                <span class="badge-sale">${product.discountPercent}% OFF</span>
            </c:if>
        </div>
        <div class="product-actions">
            <button class="action-icon-btn ${product.inWishlist ? 'wishlisted' : ''}"
                    onclick="addToWishlist(${product.id})" title="Add to Wishlist" id="wishBtn-${product.id}">
                <i class="${product.inWishlist ? 'fas' : 'far'} fa-heart"></i>
            </button>
            <a href="${pageContext.request.contextPath}/product/${product.slug}" class="action-icon-btn" title="View Details">
                <i class="fas fa-eye"></i>
            </a>
        </div>
    </div>
    <div class="product-info">
        <div class="product-brand">${product.brandName}</div>
        <a href="${pageContext.request.contextPath}/product/${product.slug}" class="text-decoration-none">
            <h3 class="product-title">${product.name}</h3>
        </a>
        <div class="product-rating">
            <div class="stars">
                <c:forEach begin="1" end="5" var="s">
                    <i class="fa${s <= product.averageRating ? 's' : 'r'} fa-star"></i>
                </c:forEach>
            </div>
            <span class="rating-count">(${product.totalRatings})</span>
        </div>
        <div class="product-price">
            <span class="price-sale">${product.formattedPrice}</span>
            <c:if test="${not empty product.formattedOriginalPrice}">
                <span class="price-original">${product.formattedOriginalPrice}</span>
            </c:if>
        </div>
        <div class="mb-2">
            <c:choose>
                <c:when test="${product.stockStatus == 'IN_STOCK'}">
                    <span class="stock-in"><i class="fas fa-check-circle me-1"></i>In Stock</span>
                </c:when>
                <c:when test="${product.stockStatus == 'LOW_STOCK'}">
                    <span class="stock-low"><i class="fas fa-exclamation-triangle me-1"></i>Only ${product.availableQuantity} left!</span>
                </c:when>
                <c:otherwise>
                    <span class="stock-out"><i class="fas fa-times-circle me-1"></i>Out of Stock</span>
                </c:otherwise>
            </c:choose>
        </div>
        <c:choose>
            <c:when test="${product.inStock}">
                <button class="btn-add-cart" onclick="addToCart(${product.id}, 1)" id="addCartBtn-${product.id}">
                    <i class="fas fa-cart-plus"></i> Add to Cart
                </button>
            </c:when>
            <c:otherwise>
                <button class="btn-add-cart" disabled style="background:#94A3B8;cursor:not-allowed;">
                    <i class="fas fa-times-circle"></i> Out of Stock
                </button>
            </c:otherwise>
        </c:choose>
    </div>
</div>
