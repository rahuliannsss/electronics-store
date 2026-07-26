<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="${product.name}" scope="request"/>
<jsp:include page="/WEB-INF/views/jsp/common/header.jsp"/>

<div class="container py-4">
    <!-- Breadcrumb -->
    <nav aria-label="breadcrumb" class="mb-3">
        <ol class="breadcrumb">
            <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/">Home</a></li>
            <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/products">Products</a></li>
            <c:if test="${not empty product.categoryName}">
                <li class="breadcrumb-item">
                    <a href="${pageContext.request.contextPath}/products?category=${product.categorySlug}">${product.categoryName}</a>
                </li>
            </c:if>
            <li class="breadcrumb-item active">${product.name}</li>
        </ol>
    </nav>

    <div class="row g-4">
        <!-- ====== IMAGE GALLERY ====== -->
        <div class="col-lg-5">
            <div style="position:sticky;top:80px;">
                <!-- Main Image -->
                <div style="background:#F8FAFC;border-radius:16px;padding:24px;text-align:center;margin-bottom:12px;border:1px solid #E2E8F0;">
                    <img id="mainProductImage"
                         src="${not empty product.mainImageUrl ? product.mainImageUrl : pageContext.request.contextPath.concat('/resources/images/no-image.png')}"
                         alt="${product.name}" style="max-height:380px;max-width:100%;object-fit:contain;transition:transform .3s;"
                         onmouseover="this.style.transform='scale(1.05)'" onmouseout="this.style.transform='scale(1)'">
                </div>
                <!-- Thumbnails -->
                <c:if test="${fn:length(product.imageList) > 1}">
                    <div class="d-flex gap-2 flex-wrap justify-content-center">
                        <c:forEach var="img" items="${product.imageList}" varStatus="st">
                            <img src="${img}" alt="Thumbnail ${st.index + 1}"
                                 onclick="document.getElementById('mainProductImage').src='${img}'"
                                 style="width:70px;height:70px;object-fit:contain;border-radius:8px;border:2px solid #E2E8F0;cursor:pointer;padding:4px;background:#fff;transition:border-color .2s;"
                                 onmouseover="this.style.borderColor='#2563EB'" onmouseout="this.style.borderColor='#E2E8F0'">
                        </c:forEach>
                    </div>
                </c:if>
            </div>
        </div>

        <!-- ====== PRODUCT DETAILS ====== -->
        <div class="col-lg-7">
            <div style="background:#fff;border-radius:16px;padding:28px;box-shadow:0 2px 8px rgba(0,0,0,.06);">
                <p style="color:#2563EB;font-size:.8rem;font-weight:600;text-transform:uppercase;letter-spacing:1px;">${product.brandName} &middot; ${product.categoryName}</p>
                <h1 style="font-size:1.5rem;font-weight:700;color:#0F172A;line-height:1.3;">${product.name}</h1>

                <!-- Rating Row -->
                <div class="d-flex align-items-center gap-3 my-2">
                    <div class="d-flex align-items-center gap-1" style="color:#F59E0B;font-size:.9rem;">
                        <c:forEach begin="1" end="5" var="s">
                            <i class="fa${s <= product.averageRating ? 's' : 'r'} fa-star"></i>
                        </c:forEach>
                        <span style="color:#0F172A;font-weight:700;margin-left:4px;">${product.formattedRating}</span>
                    </div>
                    <span style="color:#64748B;font-size:.875rem;">${product.totalRatings} reviews</span>
                    <span style="color:#94A3B8;">|</span>
                    <c:choose>
                        <c:when test="${product.inStock}">
                            <span style="color:#10B981;font-size:.875rem;font-weight:600;"><i class="fas fa-check-circle me-1"></i>In Stock</span>
                        </c:when>
                        <c:otherwise>
                            <span style="color:#EF4444;font-size:.875rem;font-weight:600;"><i class="fas fa-times-circle me-1"></i>Out of Stock</span>
                        </c:otherwise>
                    </c:choose>
                </div>

                <!-- Price -->
                <div class="my-3 p-3" style="background:#F8FAFC;border-radius:12px;border-left:4px solid #2563EB;">
                    <div class="d-flex align-items-baseline gap-3 flex-wrap">
                        <span style="font-size:2rem;font-weight:800;color:#0F172A;">${product.formattedPrice}</span>
                        <c:if test="${not empty product.formattedOriginalPrice}">
                            <span style="font-size:1.1rem;color:#94A3B8;text-decoration:line-through;">${product.formattedOriginalPrice}</span>
                            <span style="background:#D1FAE5;color:#059669;padding:3px 10px;border-radius:6px;font-size:.85rem;font-weight:700;">${product.discountPercent}% OFF</span>
                        </c:if>
                    </div>
                    <c:if test="${not empty product.formattedSavings}">
                        <p style="color:#059669;font-size:.875rem;margin:4px 0 0;">You save ${product.formattedSavings}!</p>
                    </c:if>
                    <p style="color:#64748B;font-size:.8rem;margin:4px 0 0;"><i class="fas fa-truck me-1"></i>Free delivery on orders above ₹499</p>
                </div>

                <!-- Short Description -->
                <c:if test="${not empty product.shortDescription}">
                    <p style="color:#475569;font-size:.9rem;line-height:1.6;">${product.shortDescription}</p>
                </c:if>

                <!-- Highlights -->
                <div class="d-flex flex-wrap gap-2 mb-3">
                    <c:if test="${not empty product.ram}"><span class="spec-chip"><i class="fas fa-memory me-1"></i>${product.ram} RAM</span></c:if>
                    <c:if test="${not empty product.storage}"><span class="spec-chip"><i class="fas fa-hdd me-1"></i>${product.storage}</span></c:if>
                    <c:if test="${not empty product.processor}"><span class="spec-chip"><i class="fas fa-microchip me-1"></i>${product.processor}</span></c:if>
                    <c:if test="${not empty product.screenSize}"><span class="spec-chip"><i class="fas fa-tv me-1"></i>${product.screenSize}</span></c:if>
                    <c:if test="${not empty product.color}"><span class="spec-chip"><i class="fas fa-palette me-1"></i>${product.color}</span></c:if>
                </div>

                <!-- Quantity & Add to Cart -->
                <div class="d-flex gap-3 align-items-center flex-wrap mb-3">
                    <div class="qty-selector d-flex align-items-center" style="background:#F1F5F9;border-radius:10px;overflow:hidden;">
                        <button onclick="changeQty(-1)" style="background:none;border:none;padding:10px 14px;font-size:1.1rem;cursor:pointer;color:#0F172A;">−</button>
                        <input type="number" id="productQty" value="1" min="1" max="${product.availableQuantity}"
                               style="width:50px;border:none;background:none;text-align:center;font-weight:700;font-size:1rem;outline:none;">
                        <button onclick="changeQty(1)" style="background:none;border:none;padding:10px 14px;font-size:1.1rem;cursor:pointer;color:#0F172A;">+</button>
                    </div>
                    <c:choose>
                        <c:when test="${product.inStock}">
                            <button onclick="addToCartDetail(${product.id})" class="btn-add-cart" style="flex:1;min-width:160px;padding:12px 24px;font-size:1rem;">
                                <i class="fas fa-cart-plus me-2"></i>Add to Cart
                            </button>
                            <button onclick="buyNow(${product.id})"
                                    style="flex:1;min-width:140px;background:#F59E0B;color:#fff;border:none;border-radius:12px;padding:12px 24px;font-size:1rem;font-weight:700;cursor:pointer;transition:background .2s;"
                                    onmouseover="this.style.background='#D97706'" onmouseout="this.style.background='#F59E0B'">
                                <i class="fas fa-bolt me-2"></i>Buy Now
                            </button>
                        </c:when>
                        <c:otherwise>
                            <button disabled style="flex:1;background:#94A3B8;color:#fff;border:none;border-radius:12px;padding:12px 24px;font-size:1rem;cursor:not-allowed;">
                                Out of Stock
                            </button>
                        </c:otherwise>
                    </c:choose>
                    <button onclick="addToWishlist(${product.id})" id="detailWishBtn"
                            style="width:48px;height:48px;background:#FFF1F2;border:none;border-radius:12px;cursor:pointer;font-size:1.1rem;color:#F43F5E;transition:transform .2s;"
                            title="Add to Wishlist">
                        <i class="${product.inWishlist ? 'fas' : 'far'} fa-heart"></i>
                    </button>
                </div>

                <!-- Share -->
                <div class="d-flex align-items-center gap-2 mt-2">
                    <span style="font-size:.8rem;color:#94A3B8;">Share:</span>
                    <a href="https://twitter.com/intent/tweet?text=${product.name}&url=${pageContext.request.requestURL}" target="_blank" style="color:#1DA1F2;"><i class="fab fa-twitter fa-lg"></i></a>
                    <a href="https://www.facebook.com/sharer/sharer.php?u=${pageContext.request.requestURL}" target="_blank" style="color:#1877F2;"><i class="fab fa-facebook fa-lg"></i></a>
                    <a href="https://api.whatsapp.com/send?text=${product.name}%20${pageContext.request.requestURL}" target="_blank" style="color:#25D366;"><i class="fab fa-whatsapp fa-lg"></i></a>
                </div>
            </div>
        </div>
    </div>

    <!-- ====== PRODUCT TABS ====== -->
    <div class="mt-4">
        <ul class="nav nav-tabs" id="productTabs">
            <li class="nav-item"><button class="nav-link active" data-bs-toggle="tab" data-bs-target="#tabDescription">Description</button></li>
            <li class="nav-item"><button class="nav-link" data-bs-toggle="tab" data-bs-target="#tabSpecs">Specifications</button></li>
            <li class="nav-item"><button class="nav-link" data-bs-toggle="tab" data-bs-target="#tabReviews">Reviews (${product.totalRatings})</button></li>
            <li class="nav-item"><button class="nav-link" data-bs-toggle="tab" data-bs-target="#tabShipping">Shipping &amp; Returns</button></li>
        </ul>
        <div class="tab-content" style="background:#fff;border:1px solid #E2E8F0;border-top:none;border-radius:0 0 16px 16px;padding:24px;">
            <!-- Description -->
            <div class="tab-pane fade show active" id="tabDescription">
                <div style="color:#475569;line-height:1.8;">${product.description}</div>
            </div>

            <!-- Specifications -->
            <div class="tab-pane fade" id="tabSpecs">
                <table class="table table-striped" style="font-size:.9rem;">
                    <tbody>
                        <c:if test="${not empty product.specs}">
                            <c:forEach var="spec" items="${product.specs}">
                                <tr><th style="width:35%;color:#64748B;font-weight:600;">${spec.key}</th><td>${spec.value}</td></tr>
                            </c:forEach>
                        </c:if>
                        <c:if test="${not empty product.processor}"><tr><th style="color:#64748B;">Processor</th><td>${product.processor}</td></tr></c:if>
                        <c:if test="${not empty product.ram}"><tr><th style="color:#64748B;">RAM</th><td>${product.ram}</td></tr></c:if>
                        <c:if test="${not empty product.storage}"><tr><th style="color:#64748B;">Storage</th><td>${product.storage}</td></tr></c:if>
                        <c:if test="${not empty product.screenSize}"><tr><th style="color:#64748B;">Screen Size</th><td>${product.screenSize}</td></tr></c:if>
                        <c:if test="${not empty product.color}"><tr><th style="color:#64748B;">Color</th><td>${product.color}</td></tr></c:if>
                        <c:if test="${not empty product.connectivity}"><tr><th style="color:#64748B;">Connectivity</th><td>${product.connectivity}</td></tr></c:if>
                        <c:if test="${not empty product.weight}"><tr><th style="color:#64748B;">Weight</th><td>${product.weight}</td></tr></c:if>
                        <tr><th style="color:#64748B;">SKU</th><td style="font-family:monospace;">${product.sku}</td></tr>
                    </tbody>
                </table>
            </div>

            <!-- Reviews -->
            <div class="tab-pane fade" id="tabReviews">
                <c:if test="${empty reviews.content}">
                    <div class="text-center py-4">
                        <i class="fas fa-star fa-3x text-muted mb-3"></i>
                        <p class="text-muted">No reviews yet. Be the first to review!</p>
                    </div>
                </c:if>
                <c:forEach var="review" items="${reviews.content}">
                    <div class="review-card mb-3 p-3" style="background:#F8FAFC;border-radius:12px;border:1px solid #E2E8F0;">
                        <div class="d-flex gap-3 align-items-start">
                            <div style="width:42px;height:42px;background:#2563EB;color:#fff;border-radius:50%;display:flex;align-items:center;justify-content:center;font-weight:700;font-size:.9rem;flex-shrink:0;">
                                ${review.customerInitials}
                            </div>
                            <div style="flex:1;">
                                <div class="d-flex justify-content-between align-items-center flex-wrap">
                                    <span style="font-weight:600;font-size:.9rem;">${review.customerName}</span>
                                    <span style="color:#94A3B8;font-size:.8rem;">${review.createdAt}</span>
                                </div>
                                <div style="color:#F59E0B;font-size:.85rem;margin:2px 0;">
                                    <c:forEach begin="1" end="5" var="s">
                                        <i class="fa${s <= review.rating ? 's' : 'r'} fa-star"></i>
                                    </c:forEach>
                                    <span style="color:#475569;margin-left:6px;font-size:.8rem;">${review.ratingLabel}</span>
                                    <c:if test="${review.verified}">
                                        <span style="background:#D1FAE5;color:#059669;padding:1px 8px;border-radius:4px;font-size:.75rem;margin-left:6px;">✓ Verified Purchase</span>
                                    </c:if>
                                </div>
                                <c:if test="${not empty review.title}"><p style="font-weight:600;font-size:.9rem;margin:4px 0;">${review.title}</p></c:if>
                                <p style="color:#475569;font-size:.875rem;margin:0;">${review.comment}</p>
                            </div>
                        </div>
                    </div>
                </c:forEach>

                <!-- Write Review Form -->
                <c:choose>
                    <c:when test="${not empty pageContext.request.userPrincipal and not hasReviewed}">
                        <div class="mt-4 p-4" style="background:#EFF6FF;border-radius:12px;border:1px dashed #2563EB;">
                            <h5 style="font-weight:700;margin-bottom:16px;">Write a Review</h5>
                            <form action="${pageContext.request.contextPath}/product/${product.slug}/review" method="POST">
                                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                <div class="mb-3">
                                    <label style="font-weight:600;font-size:.875rem;">Rating</label>
                                    <div class="star-rating-input d-flex gap-1 mt-1" id="starInput">
                                        <c:forEach begin="1" end="5" var="s">
                                            <i class="far fa-star fa-2x" data-value="${s}" onclick="setRating(${s})" style="color:#F59E0B;cursor:pointer;transition:transform .1s;" id="star-${s}"></i>
                                        </c:forEach>
                                        <input type="hidden" name="rating" id="ratingInput" required>
                                    </div>
                                </div>
                                <div class="mb-3">
                                    <input type="text" name="title" class="form-control" placeholder="Review title (optional)" style="border-radius:10px;">
                                </div>
                                <div class="mb-3">
                                    <textarea name="comment" class="form-control" rows="4" placeholder="Share your experience..." required style="border-radius:10px;"></textarea>
                                </div>
                                <button type="submit" class="btn" style="background:#2563EB;color:#fff;border-radius:10px;padding:10px 24px;font-weight:600;">
                                    <i class="fas fa-paper-plane me-2"></i>Submit Review
                                </button>
                            </form>
                        </div>
                    </c:when>
                    <c:when test="${hasReviewed}">
                        <div class="mt-3 p-3" style="background:#F0FDF4;border-radius:10px;color:#059669;font-size:.875rem;">
                            <i class="fas fa-check-circle me-2"></i>You've already reviewed this product. Thank you!
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="mt-3 p-3" style="background:#F8FAFC;border-radius:10px;font-size:.875rem;color:#64748B;">
                            <a href="${pageContext.request.contextPath}/auth/login">Login</a> to write a review.
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>

            <!-- Shipping -->
            <div class="tab-pane fade" id="tabShipping">
                <div class="row g-3">
                    <div class="col-md-4">
                        <div class="p-3 text-center" style="background:#EFF6FF;border-radius:12px;">
                            <i class="fas fa-truck fa-2x mb-2" style="color:#2563EB;"></i>
                            <h6 style="font-weight:700;">Free Delivery</h6>
                            <p style="font-size:.8rem;color:#64748B;">On orders above ₹499. Usually delivered in 2–5 business days.</p>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="p-3 text-center" style="background:#F0FDF4;border-radius:12px;">
                            <i class="fas fa-undo fa-2x mb-2" style="color:#10B981;"></i>
                            <h6 style="font-weight:700;">10-Day Returns</h6>
                            <p style="font-size:.8rem;color:#64748B;">Easy no-questions-asked returns within 10 days of delivery.</p>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="p-3 text-center" style="background:#FFF7ED;border-radius:12px;">
                            <i class="fas fa-shield-alt fa-2x mb-2" style="color:#F59E0B;"></i>
                            <h6 style="font-weight:700;">1-Year Warranty</h6>
                            <p style="font-size:.8rem;color:#64748B;">All products carry minimum 1-year manufacturer warranty.</p>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- ====== RELATED PRODUCTS ====== -->
    <c:if test="${not empty relatedProducts}">
        <div class="mt-5">
            <h2 class="section-title mb-3">Related Products</h2>
            <div style="display:flex;gap:20px;overflow-x:auto;padding-bottom:8px;">
                <c:forEach var="rp" items="${relatedProducts}">
                    <div style="min-width:220px;max-width:220px;">
                        <c:set var="product" value="${rp}" scope="request"/>
                        <jsp:include page="/WEB-INF/views/jsp/product/product-card.jsp"/>
                    </div>
                </c:forEach>
            </div>
        </div>
    </c:if>
</div>

<script>
function changeQty(delta) {
    const input = document.getElementById('productQty');
    let val = parseInt(input.value) + delta;
    val = Math.max(1, Math.min(val, parseInt(input.max) || 99));
    input.value = val;
}
function addToCartDetail(pid) {
    addToCart(pid, parseInt(document.getElementById('productQty').value) || 1);
}
function buyNow(pid) {
    const qty = parseInt(document.getElementById('productQty').value) || 1;
    fetch('${pageContext.request.contextPath}/cart/add', {
        method: 'POST', headers: {'Content-Type': 'application/x-www-form-urlencoded',
            '${_csrf.headerName}': '${_csrf.token}'},
        body: 'productId=' + pid + '&quantity=' + qty
    }).then(() => { window.location.href = '${pageContext.request.contextPath}/checkout'; });
}
function setRating(val) {
    document.getElementById('ratingInput').value = val;
    for (let i = 1; i <= 5; i++) {
        const el = document.getElementById('star-' + i);
        el.className = i <= val ? 'fas fa-star fa-2x' : 'far fa-star fa-2x';
        el.style.transform = i === val ? 'scale(1.2)' : 'scale(1)';
    }
}
</script>

<jsp:include page="/WEB-INF/views/jsp/common/footer.jsp"/>
