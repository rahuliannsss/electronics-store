<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="description" content="${pageDescription != null ? pageDescription : 'ElectronicsHub - Premium Electronics Store. Shop the latest laptops, smartphones, TVs, and more.'}">
    <meta name="keywords" content="${pageKeywords != null ? pageKeywords : 'electronics, laptops, smartphones, tablets, TVs, cameras, shop online'}">
    <meta name="author" content="ElectronicsHub">
    <title>${pageTitle != null ? pageTitle : 'ElectronicsHub'} - Premium Electronics Store</title>

    <!-- CSRF tokens for AJAX -->
    <meta name="_csrf" content="${_csrf.token}">
    <meta name="_csrf_header" content="${_csrf.headerName}">

    <!-- Open Graph -->
    <meta property="og:title" content="${pageTitle != null ? pageTitle : 'ElectronicsHub'}">
    <meta property="og:description" content="Shop premium electronics at ElectronicsHub">
    <meta property="og:type" content="website">
    <meta property="og:url" content="${pageContext.request.requestURL}">

    <!-- Favicon -->
    <link rel="icon" type="image/x-icon" href="${pageContext.request.contextPath}/resources/images/favicon.ico">

    <!-- Google Fonts: Poppins -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">

    <!-- Font Awesome 6 -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">

    <!-- Bootstrap 5 -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css">

    <!-- Custom Styles -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css">

    <!-- Page-specific CSS -->
    <c:if test="${not empty extraCss}">
        <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/${extraCss}">
    </c:if>
</head>
<body>

<!-- =========================================================
     SITE HEADER
     ========================================================= -->
<header class="site-header" id="site-header">
    <!-- Top Bar -->
    <div class="header-top">
        <div class="container">
            <div class="d-flex justify-content-between align-items-center">
                <div class="d-flex align-items-center gap-3">
                    <span><i class="fas fa-phone-alt me-1"></i> +91-9876543210</span>
                    <span class="d-none d-md-inline"><i class="fas fa-envelope me-1"></i> support@electronicshub.com</span>
                    <span class="d-none d-md-inline"><i class="fas fa-truck me-1"></i> Free shipping on orders above ₹499</span>
                </div>
                <div class="d-flex align-items-center gap-3">
                    <c:choose>
                        <c:when test="${not empty pageContext.request.userPrincipal}">
                            <span><i class="fas fa-user me-1"></i> ${pageContext.request.userPrincipal.name}</span>
                            <a href="${pageContext.request.contextPath}/logout" style="color:#94A3B8;font-size:.75rem;text-decoration:none;">Logout</a>
                        </c:when>
                        <c:otherwise>
                            <a href="${pageContext.request.contextPath}/auth/login" style="color:#94A3B8;font-size:.75rem;text-decoration:none;"><i class="fas fa-user me-1"></i>Login</a>
                            <a href="${pageContext.request.contextPath}/auth/register" style="color:#94A3B8;font-size:.75rem;text-decoration:none;">Register</a>
                        </c:otherwise>
                    </c:choose>
                    <button onclick="toggleDarkMode()" style="background:none;border:none;color:#94A3B8;cursor:pointer;font-size:.85rem;" title="Toggle Dark Mode">
                        <i class="fas fa-moon" id="darkModeIcon"></i>
                    </button>
                </div>
            </div>
        </div>
    </div>

    <!-- Header Main -->
    <div class="header-main">
        <div class="container">
            <div class="d-flex align-items-center gap-3 w-100">
                <!-- Logo -->
                <a href="${pageContext.request.contextPath}/" class="site-logo text-decoration-none">
                    <i class="fas fa-bolt"></i> ElectronicsHub
                </a>

                <!-- Search Bar -->
                <div class="header-search flex-grow-1 position-relative" style="max-width:600px;">
                    <form action="${pageContext.request.contextPath}/search" method="GET" class="d-flex w-100" style="border-radius:50px;overflow:hidden;background:#F1F5F9;border:2px solid transparent;" id="headerSearchForm">
                        <select name="category" class="search-category" style="background:transparent;border:none;padding:10px 12px;font-size:.8rem;color:#64748B;cursor:pointer;border-right:1px solid #E2E8F0;">
                            <option value="">All</option>
                            <c:forEach var="cat" items="${headerCategories}">
                                <option value="${cat.slug}">${cat.name}</option>
                            </c:forEach>
                        </select>
                        <input type="text" name="q" id="headerSearch" class="search-input flex-grow-1"
                               placeholder="Search for laptops, phones, TVs..."
                               value="${param.q}" autocomplete="off"
                               style="border:none;background:transparent;padding:10px 12px;font-size:.9rem;outline:none;">
                        <button type="submit" class="search-btn" style="background:#2563EB;color:#fff;border:none;padding:10px 20px;cursor:pointer;">
                            <i class="fas fa-search"></i>
                        </button>
                    </form>
                    <!-- Autocomplete dropdown renders here via JS -->
                    <div class="search-suggestions" id="searchSuggestions" style="display:none;"></div>
                </div>

                <!-- Action Buttons -->
                <div class="header-actions d-flex align-items-center gap-1">
                    <!-- Wishlist -->
                    <a href="${pageContext.request.contextPath}/wishlist" class="action-btn" title="Wishlist">
                        <i class="fas fa-heart"></i>
                        <span class="action-badge wishlist-badge" style="${wishlistCount > 0 ? '' : 'display:none;'}">${wishlistCount > 0 ? wishlistCount : ''}</span>
                    </a>

                    <!-- Cart -->
                    <a href="${pageContext.request.contextPath}/cart" class="action-btn" title="Cart">
                        <i class="fas fa-shopping-cart"></i>
                        <span class="action-badge cart-badge" style="${cartItemCount > 0 ? '' : 'display:none;'}">${cartItemCount > 0 ? cartItemCount : ''}</span>
                    </a>

                    <!-- Profile / Login -->
                    <c:choose>
                        <c:when test="${not empty pageContext.request.userPrincipal}">
                            <a href="${pageContext.request.contextPath}/user/profile" class="action-btn" title="My Account">
                                <i class="fas fa-user-circle"></i>
                            </a>
                        </c:when>
                        <c:otherwise>
                            <a href="${pageContext.request.contextPath}/auth/login" class="action-btn" title="Login">
                                <i class="fas fa-sign-in-alt"></i>
                            </a>
                        </c:otherwise>
                    </c:choose>

                    <!-- Mobile Menu Hamburger -->
                    <button class="action-btn d-lg-none" id="mobileMenuToggle" title="Menu">
                        <i class="fas fa-bars"></i>
                    </button>
                </div>
            </div>
        </div>
    </div>

    <!-- Navigation Bar -->
    <nav class="header-nav d-none d-lg-block">
        <div class="container">
            <ul class="d-flex align-items-center m-0 p-0">
                <li><a href="${pageContext.request.contextPath}/" class="${activePage == 'home' ? 'active' : ''}">
                    <i class="fas fa-home me-1"></i> Home</a></li>
                <li class="mega-menu-wrapper">
                    <a href="${pageContext.request.contextPath}/products" class="${activePage == 'products' ? 'active' : ''}">
                        <i class="fas fa-th me-1"></i> Products <i class="fas fa-chevron-down ms-1" style="font-size:.7rem;"></i>
                    </a>
                    <div class="mega-menu" id="megaMenu">
                        <c:forEach var="cat" items="${headerCategories}">
                            <div class="mega-menu-item">
                                <a href="${pageContext.request.contextPath}/products/category/${cat.slug}">
                                    <i class="fas fa-tag"></i> ${cat.name}
                                </a>
                            </div>
                        </c:forEach>
                    </div>
                </li>
                <li><a href="${pageContext.request.contextPath}/products/category/laptops">
                    <i class="fas fa-laptop me-1"></i> Laptops</a></li>
                <li><a href="${pageContext.request.contextPath}/products/category/smartphones">
                    <i class="fas fa-mobile-alt me-1"></i> Smartphones</a></li>
                <li><a href="${pageContext.request.contextPath}/products/category/televisions">
                    <i class="fas fa-tv me-1"></i> TVs</a></li>
                <li><a href="${pageContext.request.contextPath}/products/category/cameras">
                    <i class="fas fa-camera me-1"></i> Cameras</a></li>
                <li><a href="${pageContext.request.contextPath}/products/sale" style="color:#F59E0B!important;font-weight:700;">
                    <i class="fas fa-tag me-1"></i> Sale 🔥</a></li>
                <c:if test="${pageContext.request.isUserInRole('ROLE_ADMIN') or pageContext.request.isUserInRole('ROLE_MANAGER')}">
                    <li class="ms-auto"><a href="${pageContext.request.contextPath}/admin/dashboard"
                        style="background:rgba(245,158,11,.2);color:#F59E0B!important;">
                        <i class="fas fa-tachometer-alt me-1"></i> Admin</a></li>
                </c:if>
            </ul>
        </div>
    </nav>
</header>

<!-- Mobile Menu Drawer -->
<div class="mobile-menu-overlay" id="mobileOverlay" style="display:none;position:fixed;inset:0;background:rgba(0,0,0,.5);z-index:1100;" onclick="closeMobileMenu()"></div>
<div class="mobile-menu-drawer" id="mobileDrawer"
     style="position:fixed;top:0;left:0;width:280px;height:100vh;background:#0F172A;z-index:1200;transform:translateX(-100%);transition:transform .3s;overflow-y:auto;padding:20px 0;">
    <div class="px-4 py-3 d-flex justify-content-between align-items-center border-bottom border-secondary">
        <a href="${pageContext.request.contextPath}/" class="site-logo" style="font-size:1.2rem;">
            <i class="fas fa-bolt"></i> ElectronicsHub
        </a>
        <button onclick="closeMobileMenu()" style="background:none;border:none;color:#fff;font-size:1.5rem;cursor:pointer;">&times;</button>
    </div>
    <nav class="mt-2">
        <a href="${pageContext.request.contextPath}/" class="d-block px-4 py-3 text-white text-decoration-none border-bottom border-secondary" style="font-size:.9rem;"><i class="fas fa-home me-2"></i>Home</a>
        <a href="${pageContext.request.contextPath}/products" class="d-block px-4 py-3 text-white text-decoration-none border-bottom border-secondary" style="font-size:.9rem;"><i class="fas fa-th me-2"></i>All Products</a>
        <a href="${pageContext.request.contextPath}/cart" class="d-block px-4 py-3 text-white text-decoration-none border-bottom border-secondary" style="font-size:.9rem;"><i class="fas fa-shopping-cart me-2"></i>Cart (${cartItemCount})</a>
        <a href="${pageContext.request.contextPath}/wishlist" class="d-block px-4 py-3 text-white text-decoration-none border-bottom border-secondary" style="font-size:.9rem;"><i class="fas fa-heart me-2"></i>Wishlist</a>
        <c:if test="${not empty pageContext.request.userPrincipal}">
            <a href="${pageContext.request.contextPath}/user/profile" class="d-block px-4 py-3 text-white text-decoration-none border-bottom border-secondary" style="font-size:.9rem;"><i class="fas fa-user me-2"></i>Profile</a>
            <a href="${pageContext.request.contextPath}/user/orders" class="d-block px-4 py-3 text-white text-decoration-none border-bottom border-secondary" style="font-size:.9rem;"><i class="fas fa-box me-2"></i>Orders</a>
            <a href="${pageContext.request.contextPath}/logout" class="d-block px-4 py-3" style="font-size:.9rem;color:#EF4444;text-decoration:none;"><i class="fas fa-sign-out-alt me-2"></i>Logout</a>
        </c:if>
        <c:if test="${empty pageContext.request.userPrincipal}">
            <a href="${pageContext.request.contextPath}/auth/login" class="d-block px-4 py-3 text-white text-decoration-none" style="font-size:.9rem;"><i class="fas fa-sign-in-alt me-2"></i>Login / Register</a>
        </c:if>
    </nav>
</div>

<!-- Flash Messages -->
<c:if test="${not empty successMessage}">
    <div class="alert alert-success alert-dismissible fade show m-0 rounded-0" style="z-index:999;position:relative;">
        <div class="container"><i class="fas fa-check-circle me-2"></i>${successMessage}
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
    </div>
</c:if>
<c:if test="${not empty errorMessage}">
    <div class="alert alert-danger alert-dismissible fade show m-0 rounded-0" style="z-index:999;position:relative;">
        <div class="container"><i class="fas fa-exclamation-circle me-2"></i>${errorMessage}
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
    </div>
</c:if>
