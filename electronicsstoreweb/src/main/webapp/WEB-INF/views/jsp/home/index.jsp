<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="ElectronicsHub - Shop Premium Electronics Online" scope="request"/>
<c:set var="activePage" value="home" scope="request"/>
<jsp:include page="/WEB-INF/views/jsp/common/header.jsp"/>

<!-- =========================================================
     HERO SLIDER
     ========================================================= -->
<section class="hero-section" id="heroSection">
    <div class="hero-slider" id="heroSlider">

        <!-- Slide 1: Featured Deal -->
        <div class="hero-slide hero-slide-1 active" style="display:block;">
            <div class="container">
                <div class="row align-items-center">
                    <div class="col-lg-6 hero-content">
                        <span class="hero-badge"><i class="fas fa-fire me-1"></i> Limited Time Offer</span>
                        <h1 class="hero-title">
                            The Ultimate<br>
                            <span class="highlight">Gaming Laptop</span><br>
                            Experience
                        </h1>
                        <p class="hero-subtitle">RTX 4080, 32GB RAM, 1TB NVMe SSD. Dominate every game. Starting from <strong style="color:#F59E0B;">₹1,29,999</strong></p>
                        <div class="hero-buttons">
                            <a href="${pageContext.request.contextPath}/products/category/laptops"
                               class="btn btn-amber btn-lg"><i class="fas fa-shopping-bag me-2"></i>Shop Now</a>
                            <a href="${pageContext.request.contextPath}/products/sale"
                               class="btn btn-outline btn-lg" style="border-color:rgba(255,255,255,.5);color:#fff;">
                               <i class="fas fa-tag me-2"></i>View Deals</a>
                        </div>
                        <!-- Counter -->
                        <div class="d-flex gap-4 mt-4">
                            <div style="text-align:center;">
                                <div style="font-size:1.5rem;font-weight:800;color:#F59E0B;" id="countProducts">5000+</div>
                                <div style="font-size:.75rem;color:rgba(255,255,255,.7);">Products</div>
                            </div>
                            <div style="text-align:center;">
                                <div style="font-size:1.5rem;font-weight:800;color:#F59E0B;">50K+</div>
                                <div style="font-size:.75rem;color:rgba(255,255,255,.7);">Happy Customers</div>
                            </div>
                            <div style="text-align:center;">
                                <div style="font-size:1.5rem;font-weight:800;color:#F59E0B;">100+</div>
                                <div style="font-size:.75rem;color:rgba(255,255,255,.7);">Brands</div>
                            </div>
                        </div>
                    </div>
                    <div class="col-lg-6 d-none d-lg-flex justify-content-center">
                        <div style="position:relative;width:420px;height:420px;">
                            <div style="position:absolute;inset:0;background:radial-gradient(circle,rgba(37,99,235,.3) 0%,transparent 70%);border-radius:50%;animation:pulse 3s infinite;"></div>
                            <div style="display:flex;align-items:center;justify-content:center;height:100%;font-size:12rem;opacity:.2;">💻</div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Slide 2: Smartphones -->
        <div class="hero-slide hero-slide-2" style="display:none;">
            <div class="container">
                <div class="row align-items-center">
                    <div class="col-lg-6 hero-content">
                        <span class="hero-badge"><i class="fas fa-mobile-alt me-1"></i> New Arrivals</span>
                        <h1 class="hero-title">
                            Next-Gen<br>
                            <span class="highlight">Smartphones</span><br>
                            Are Here
                        </h1>
                        <p class="hero-subtitle">200MP cameras, 5G connectivity, all-day battery. Experience the future of mobile technology.</p>
                        <div class="hero-buttons">
                            <a href="${pageContext.request.contextPath}/products/category/smartphones"
                               class="btn btn-amber btn-lg"><i class="fas fa-mobile-alt me-2"></i>Explore Phones</a>
                        </div>
                    </div>
                    <div class="col-lg-6 d-none d-lg-flex justify-content-center align-items-center" style="font-size:10rem;opacity:.25;">📱</div>
                </div>
            </div>
        </div>

        <!-- Slide 3: TVs & Audio -->
        <div class="hero-slide hero-slide-3" style="display:none;">
            <div class="container">
                <div class="row align-items-center">
                    <div class="col-lg-6 hero-content">
                        <span class="hero-badge"><i class="fas fa-tv me-1"></i> Entertainment</span>
                        <h1 class="hero-title">
                            Cinematic<br>
                            <span class="highlight">8K OLED TVs</span><br>
                            &amp; Surround Sound
                        </h1>
                        <p class="hero-subtitle">Transform your living room into a home theatre. OLED, QLED, and Neo QLED at epic prices.</p>
                        <div class="hero-buttons">
                            <a href="${pageContext.request.contextPath}/products/category/televisions"
                               class="btn btn-amber btn-lg"><i class="fas fa-tv me-2"></i>Shop TVs</a>
                        </div>
                    </div>
                    <div class="col-lg-6 d-none d-lg-flex justify-content-center align-items-center" style="font-size:10rem;opacity:.2;">📺</div>
                </div>
            </div>
        </div>

        <!-- Slider Controls -->
        <button class="slider-prev" onclick="sliderPrev()"><i class="fas fa-chevron-left"></i></button>
        <button class="slider-next" onclick="sliderNext()"><i class="fas fa-chevron-right"></i></button>
        <div class="slider-dots">
            <button class="dot active" onclick="sliderGoTo(0)"></button>
            <button class="dot" onclick="sliderGoTo(1)"></button>
            <button class="dot" onclick="sliderGoTo(2)"></button>
        </div>
    </div>
</section>

<!-- =========================================================
     ANNOUNCEMENT STRIP
     ========================================================= -->
<div style="background:#2563EB;color:#fff;padding:10px 0;overflow:hidden;">
    <div style="display:flex;gap:60px;animation:marquee 25s linear infinite;white-space:nowrap;font-size:.85rem;font-weight:500;">
        <span>🚚 Free shipping on orders above ₹499</span>
        <span>⚡ Flash Sale: Up to 60% OFF on Laptops</span>
        <span>📱 New iPhone 15 Pro — Now Available</span>
        <span>🎧 Buy 2 Get 1 FREE on Audio Products</span>
        <span>💳 0% EMI on all orders above ₹10,000</span>
        <span>🔒 100% Secure Payments | Easy Returns</span>
        <span>🚚 Free shipping on orders above ₹499</span>
        <span>⚡ Flash Sale: Up to 60% OFF on Laptops</span>
    </div>
</div>

<!-- =========================================================
     CATEGORIES SECTION
     ========================================================= -->
<section class="categories-section">
    <div class="container">
        <div class="d-flex justify-content-between align-items-end mb-4">
            <div>
                <h2 class="section-title animate-on-scroll">Browse Categories</h2>
                <p class="section-subtitle">Find your perfect device from our curated collections</p>
            </div>
            <a href="${pageContext.request.contextPath}/products" class="btn btn-outline">View All <i class="fas fa-arrow-right ms-1"></i></a>
        </div>
        <div class="categories-grid">
            <c:forEach var="cat" items="${topCategories}">
                <a href="${pageContext.request.contextPath}/products/category/${cat.slug}" class="category-card animate-on-scroll">
                    <c:choose>
                        <c:when test="${cat.imageUrl != null and not empty cat.imageUrl}">
                            <img src="${cat.imageUrl}" alt="${cat.name}" style="width:60px;height:60px;object-fit:contain;margin-bottom:12px;">
                        </c:when>
                        <c:otherwise>
                            <span class="category-icon">
                                <c:choose>
                                    <c:when test="${fn:containsIgnoreCase(cat.slug,'laptop')}">💻</c:when>
                                    <c:when test="${fn:containsIgnoreCase(cat.slug,'phone') or fn:containsIgnoreCase(cat.slug,'smart')}">📱</c:when>
                                    <c:when test="${fn:containsIgnoreCase(cat.slug,'tv') or fn:containsIgnoreCase(cat.slug,'telev')}">📺</c:when>
                                    <c:when test="${fn:containsIgnoreCase(cat.slug,'tablet')}">📲</c:when>
                                    <c:when test="${fn:containsIgnoreCase(cat.slug,'camera')}">📸</c:when>
                                    <c:when test="${fn:containsIgnoreCase(cat.slug,'audio') or fn:containsIgnoreCase(cat.slug,'head')}">🎧</c:when>
                                    <c:when test="${fn:containsIgnoreCase(cat.slug,'gaming')}">🎮</c:when>
                                    <c:when test="${fn:containsIgnoreCase(cat.slug,'watch')}">⌚</c:when>
                                    <c:otherwise>🔌</c:otherwise>
                                </c:choose>
                            </span>
                        </c:otherwise>
                    </c:choose>
                    <div class="category-name">${cat.name}</div>
                    <div class="category-count">${cat.productCount} products</div>
                </a>
            </c:forEach>
            <c:if test="${empty topCategories}">
                <!-- Fallback static categories when no data -->
                <a href="${pageContext.request.contextPath}/products/category/laptops" class="category-card"><span class="category-icon">💻</span><div class="category-name">Laptops</div></a>
                <a href="${pageContext.request.contextPath}/products/category/smartphones" class="category-card"><span class="category-icon">📱</span><div class="category-name">Smartphones</div></a>
                <a href="${pageContext.request.contextPath}/products/category/televisions" class="category-card"><span class="category-icon">📺</span><div class="category-name">Televisions</div></a>
                <a href="${pageContext.request.contextPath}/products/category/tablets" class="category-card"><span class="category-icon">📲</span><div class="category-name">Tablets</div></a>
                <a href="${pageContext.request.contextPath}/products/category/cameras" class="category-card"><span class="category-icon">📸</span><div class="category-name">Cameras</div></a>
                <a href="${pageContext.request.contextPath}/products/category/audio" class="category-card"><span class="category-icon">🎧</span><div class="category-name">Audio</div></a>
                <a href="${pageContext.request.contextPath}/products/category/gaming" class="category-card"><span class="category-icon">🎮</span><div class="category-name">Gaming</div></a>
                <a href="${pageContext.request.contextPath}/products/category/wearables" class="category-card"><span class="category-icon">⌚</span><div class="category-name">Wearables</div></a>
            </c:if>
        </div>
    </div>
</section>

<!-- =========================================================
     FEATURED PRODUCTS
     ========================================================= -->
<section class="py-5" style="background:#fff;">
    <div class="container">
        <div class="d-flex justify-content-between align-items-end mb-4">
            <div>
                <h2 class="section-title animate-on-scroll">🔥 Featured Products</h2>
                <p class="section-subtitle">Hand-picked deals just for you</p>
            </div>
            <a href="${pageContext.request.contextPath}/products" class="btn btn-outline">View All <i class="fas fa-arrow-right ms-1"></i></a>
        </div>
        <div class="product-grid">
            <c:forEach var="fp" items="${featuredProducts}">
                <c:set var="product" value="${fp}" scope="request"/>
                <jsp:include page="/WEB-INF/views/jsp/product/product-card.jsp"/>
            </c:forEach>
            <c:if test="${empty featuredProducts}">
                <div class="col-12 text-center py-5">
                    <i class="fas fa-box-open fa-3x text-muted mb-3"></i>
                    <p class="text-muted">Products are being loaded. Please check back soon!</p>
                    <a href="${pageContext.request.contextPath}/products" class="btn btn-primary">Browse All Products</a>
                </div>
            </c:if>
        </div>
    </div>
</section>

<!-- =========================================================
     PROMO BANNER ROW
     ========================================================= -->
<section class="py-4">
    <div class="container">
        <div class="row g-3">
            <div class="col-md-4">
                <div style="background:linear-gradient(135deg,#0F172A,#1E3A8A);border-radius:16px;padding:28px;color:#fff;position:relative;overflow:hidden;min-height:160px;">
                    <div style="position:absolute;top:-20px;right:-20px;font-size:6rem;opacity:.1;">📱</div>
                    <span style="background:#F59E0B;color:#fff;padding:3px 10px;border-radius:4px;font-size:.75rem;font-weight:700;">HOT DEAL</span>
                    <h3 style="margin-top:12px;font-size:1.25rem;font-weight:700;">Latest Smartphones</h3>
                    <p style="font-size:.85rem;color:rgba(255,255,255,.7);margin:6px 0 16px;">Up to 30% OFF on top brands</p>
                    <a href="${pageContext.request.contextPath}/products/category/smartphones" class="btn btn-amber btn-sm">Shop Now</a>
                </div>
            </div>
            <div class="col-md-4">
                <div style="background:linear-gradient(135deg,#7C3AED,#4F46E5);border-radius:16px;padding:28px;color:#fff;position:relative;overflow:hidden;min-height:160px;">
                    <div style="position:absolute;top:-20px;right:-20px;font-size:6rem;opacity:.1;">🎮</div>
                    <span style="background:#EF4444;color:#fff;padding:3px 10px;border-radius:4px;font-size:.75rem;font-weight:700;">NEW</span>
                    <h3 style="margin-top:12px;font-size:1.25rem;font-weight:700;">Gaming Zone</h3>
                    <p style="font-size:.85rem;color:rgba(255,255,255,.7);margin:6px 0 16px;">Consoles, PCs & accessories</p>
                    <a href="${pageContext.request.contextPath}/products/category/gaming" class="btn btn-sm" style="background:#fff;color:#7C3AED;font-weight:700;">Explore</a>
                </div>
            </div>
            <div class="col-md-4">
                <div style="background:linear-gradient(135deg,#065F46,#059669);border-radius:16px;padding:28px;color:#fff;position:relative;overflow:hidden;min-height:160px;">
                    <div style="position:absolute;top:-20px;right:-20px;font-size:6rem;opacity:.1;">🎧</div>
                    <span style="background:#F59E0B;color:#fff;padding:3px 10px;border-radius:4px;font-size:.75rem;font-weight:700;">SALE</span>
                    <h3 style="margin-top:12px;font-size:1.25rem;font-weight:700;">Audio &amp; Sound</h3>
                    <p style="font-size:.85rem;color:rgba(255,255,255,.7);margin:6px 0 16px;">Headphones, speakers & more</p>
                    <a href="${pageContext.request.contextPath}/products/category/audio" class="btn btn-sm" style="background:#fff;color:#065F46;font-weight:700;">Listen Up</a>
                </div>
            </div>
        </div>
    </div>
</section>

<!-- =========================================================
     NEW ARRIVALS
     ========================================================= -->
<section class="py-5">
    <div class="container">
        <div class="d-flex justify-content-between align-items-end mb-4">
            <div>
                <h2 class="section-title animate-on-scroll">✨ New Arrivals</h2>
                <p class="section-subtitle">The freshest products just landed</p>
            </div>
            <a href="${pageContext.request.contextPath}/products?sort=newest" class="btn btn-outline">View All <i class="fas fa-arrow-right ms-1"></i></a>
        </div>
        <div class="product-grid">
            <c:forEach var="product" items="${newArrivals}">
                <%-- Render inline product card for new arrivals --%>
                <div class="product-card animate-on-scroll">
                    <div class="product-image-wrap">
                        <a href="${pageContext.request.contextPath}/product/${product.slug}">
                            <img src="${not empty product.mainImageUrl ? product.mainImageUrl : pageContext.request.contextPath.concat('/resources/images/no-image.png')}"
                                 alt="${product.name}" class="product-image" loading="lazy">
                        </a>
                        <div class="product-badges">
                            <span class="badge-new">NEW</span>
                            <c:if test="${product.discountPercent > 0}">
                                <span class="badge-sale">${product.discountPercent}% OFF</span>
                            </c:if>
                        </div>
                        <div class="product-actions">
                            <button class="action-icon-btn ${product.inWishlist ? 'wishlisted' : ''}"
                                    onclick="addToWishlist(${product.id})" title="Add to Wishlist">
                                <i class="fa${product.inWishlist ? 's' : 'r'} fa-heart"></i>
                            </button>
                            <button class="action-icon-btn" onclick="quickView(${product.id})" title="Quick View">
                                <i class="fas fa-eye"></i>
                            </button>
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
                                <span class="price-discount">${product.discountPercent}% off</span>
                            </c:if>
                        </div>
                        <div class="mb-2">
                            <c:choose>
                                <c:when test="${product.stockStatus == 'IN_STOCK'}"><span class="stock-in"><i class="fas fa-check-circle me-1"></i>In Stock</span></c:when>
                                <c:when test="${product.stockStatus == 'LOW_STOCK'}"><span class="stock-low"><i class="fas fa-exclamation-triangle me-1"></i>Only ${product.stockQuantity} left!</span></c:when>
                                <c:otherwise><span class="stock-out"><i class="fas fa-times-circle me-1"></i>Out of Stock</span></c:otherwise>
                            </c:choose>
                        </div>
                        <c:choose>
                            <c:when test="${product.inStock}">
                                <button class="btn-add-cart" onclick="addToCart(${product.id}, 1)">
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
            </c:forEach>
        </div>
    </div>
</section>

<!-- =========================================================
     BRANDS SECTION
     ========================================================= -->
<section class="brands-section py-4">
    <div class="container">
        <h2 class="section-title text-center animate-on-scroll mb-4">Top Brands We Carry</h2>
        <div class="brands-grid">
            <a href="${pageContext.request.contextPath}/products?brand=apple" class="brand-tile">Apple</a>
            <a href="${pageContext.request.contextPath}/products?brand=samsung" class="brand-tile">Samsung</a>
            <a href="${pageContext.request.contextPath}/products?brand=sony" class="brand-tile">Sony</a>
            <a href="${pageContext.request.contextPath}/products?brand=dell" class="brand-tile">Dell</a>
            <a href="${pageContext.request.contextPath}/products?brand=hp" class="brand-tile">HP</a>
            <a href="${pageContext.request.contextPath}/products?brand=lenovo" class="brand-tile">Lenovo</a>
            <a href="${pageContext.request.contextPath}/products?brand=asus" class="brand-tile">Asus</a>
            <a href="${pageContext.request.contextPath}/products?brand=lg" class="brand-tile">LG</a>
            <a href="${pageContext.request.contextPath}/products?brand=oneplus" class="brand-tile">OnePlus</a>
            <a href="${pageContext.request.contextPath}/products?brand=xiaomi" class="brand-tile">Xiaomi</a>
        </div>
    </div>
</section>

<!-- =========================================================
     WHY CHOOSE US
     ========================================================= -->
<section class="py-5" style="background:#fff;">
    <div class="container">
        <h2 class="section-title text-center mb-5 animate-on-scroll">Why Shop with ElectronicsHub?</h2>
        <div class="row g-4 text-center">
            <div class="col-6 col-md-3">
                <div class="animate-on-scroll p-3">
                    <div style="width:64px;height:64px;background:#EFF6FF;border-radius:16px;display:flex;align-items:center;justify-content:center;margin:0 auto 16px;font-size:1.5rem;color:#2563EB;">
                        <i class="fas fa-truck"></i>
                    </div>
                    <h4 style="font-size:1rem;font-weight:700;">Free Delivery</h4>
                    <p style="font-size:.85rem;color:#64748B;">On all orders above ₹499</p>
                </div>
            </div>
            <div class="col-6 col-md-3">
                <div class="animate-on-scroll p-3">
                    <div style="width:64px;height:64px;background:#F0FDF4;border-radius:16px;display:flex;align-items:center;justify-content:center;margin:0 auto 16px;font-size:1.5rem;color:#10B981;">
                        <i class="fas fa-shield-alt"></i>
                    </div>
                    <h4 style="font-size:1rem;font-weight:700;">Secure Payments</h4>
                    <p style="font-size:.85rem;color:#64748B;">100% encrypted transactions</p>
                </div>
            </div>
            <div class="col-6 col-md-3">
                <div class="animate-on-scroll p-3">
                    <div style="width:64px;height:64px;background:#FFF7ED;border-radius:16px;display:flex;align-items:center;justify-content:center;margin:0 auto 16px;font-size:1.5rem;color:#F59E0B;">
                        <i class="fas fa-undo"></i>
                    </div>
                    <h4 style="font-size:1rem;font-weight:700;">Easy Returns</h4>
                    <p style="font-size:.85rem;color:#64748B;">10-day no-questions return policy</p>
                </div>
            </div>
            <div class="col-6 col-md-3">
                <div class="animate-on-scroll p-3">
                    <div style="width:64px;height:64px;background:#F5F3FF;border-radius:16px;display:flex;align-items:center;justify-content:center;margin:0 auto 16px;font-size:1.5rem;color:#7C3AED;">
                        <i class="fas fa-headset"></i>
                    </div>
                    <h4 style="font-size:1rem;font-weight:700;">24/7 Support</h4>
                    <p style="font-size:.85rem;color:#64748B;">Dedicated customer care team</p>
                </div>
            </div>
        </div>
    </div>
</section>

<!-- =========================================================
     NEWSLETTER
     ========================================================= -->
<section class="newsletter-section">
    <div class="container">
        <span style="display:inline-block;background:rgba(245,158,11,.2);color:#F59E0B;border:1px solid rgba(245,158,11,.4);padding:4px 14px;border-radius:50px;font-size:.8rem;font-weight:600;margin-bottom:12px;">
            📧 Newsletter
        </span>
        <h2>Stay Updated with the Latest Deals!</h2>
        <p style="color:rgba(255,255,255,.7);">Subscribe and get exclusive offers, new arrivals, and tech news delivered to your inbox.</p>
        <form class="newsletter-form" onsubmit="subscribeNewsletter(event)">
            <input type="email" class="newsletter-input" placeholder="Enter your email address..." required id="newsletterEmail">
            <button type="submit" class="newsletter-btn"><i class="fas fa-paper-plane me-2"></i>Subscribe</button>
        </form>
        <p style="font-size:.75rem;color:rgba(255,255,255,.5);margin-top:12px;">No spam. Unsubscribe anytime. We respect your privacy.</p>
    </div>
</section>

<style>
@keyframes marquee { from { transform: translateX(0); } to { transform: translateX(-50%); } }
</style>

<script>
// Newsletter subscription (mock)
function subscribeNewsletter(e) {
    e.preventDefault();
    const email = document.getElementById('newsletterEmail').value;
    if (email) {
        showToast('Thank you for subscribing! 🎉 Check your inbox for a welcome discount.', 'success');
        document.getElementById('newsletterEmail').value = '';
    }
}
</script>

<jsp:include page="/WEB-INF/views/jsp/common/footer.jsp"/>
