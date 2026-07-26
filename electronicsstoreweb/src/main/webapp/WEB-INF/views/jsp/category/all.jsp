<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="All Categories" scope="request"/>
<c:set var="activePage" value="categories" scope="request"/>
<jsp:include page="/WEB-INF/views/jsp/common/header.jsp"/>

<style>
  .cat-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(220px, 1fr)); gap: 1.5rem; }
  .cat-card {
    background: #fff; border-radius: 16px; padding: 2rem 1.5rem;
    text-align: center; text-decoration: none; color: inherit;
    box-shadow: 0 2px 12px rgba(0,0,0,.07);
    transition: transform .2s, box-shadow .2s;
    display: flex; flex-direction: column; align-items: center; gap: .75rem;
  }
  .cat-card:hover { transform: translateY(-4px); box-shadow: 0 8px 28px rgba(37,99,235,.15); color: #2563EB; }
  .cat-icon { width: 72px; height: 72px; border-radius: 50%; background: linear-gradient(135deg,#2563EB,#7C3AED);
    display: flex; align-items: center; justify-content: center; }
  .cat-icon i { font-size: 1.8rem; color: #fff; }
  .cat-name { font-size: 1rem; font-weight: 700; color: #0F172A; }
  .cat-count { font-size: .8rem; color: #64748B; }
  .cat-desc { font-size: .8rem; color: #94A3B8; line-height: 1.4; }
</style>

<div class="container py-5">
  <!-- Breadcrumb -->
  <nav aria-label="breadcrumb" class="mb-4">
    <ol class="breadcrumb">
      <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/">Home</a></li>
      <li class="breadcrumb-item active">Categories</li>
    </ol>
  </nav>

  <div class="d-flex justify-content-between align-items-center mb-4">
    <div>
      <h1 style="font-size:1.75rem;font-weight:800;color:#0F172A;">Shop by Category</h1>
      <p style="color:#64748B;margin:0;">Browse ${fn:length(categories)} product categories</p>
    </div>
  </div>

  <c:choose>
    <c:when test="${not empty categories}">
      <div class="cat-grid">
        <c:forEach var="cat" items="${categories}">
          <a href="${pageContext.request.contextPath}/products/category/${cat.slug}" class="cat-card" id="cat-${cat.id}">
            <div class="cat-icon">
              <c:choose>
                <c:when test="${fn:containsIgnoreCase(cat.name,'laptop')}"><i class="fas fa-laptop"></i></c:when>
                <c:when test="${fn:containsIgnoreCase(cat.name,'phone') or fn:containsIgnoreCase(cat.name,'mobile')}"><i class="fas fa-mobile-alt"></i></c:when>
                <c:when test="${fn:containsIgnoreCase(cat.name,'tablet')}"><i class="fas fa-tablet-alt"></i></c:when>
                <c:when test="${fn:containsIgnoreCase(cat.name,'tv') or fn:containsIgnoreCase(cat.name,'television')}"><i class="fas fa-tv"></i></c:when>
                <c:when test="${fn:containsIgnoreCase(cat.name,'audio') or fn:containsIgnoreCase(cat.name,'headphone') or fn:containsIgnoreCase(cat.name,'speaker')}"><i class="fas fa-headphones"></i></c:when>
                <c:when test="${fn:containsIgnoreCase(cat.name,'camera')}"><i class="fas fa-camera"></i></c:when>
                <c:when test="${fn:containsIgnoreCase(cat.name,'gaming')}"><i class="fas fa-gamepad"></i></c:when>
                <c:when test="${fn:containsIgnoreCase(cat.name,'wearable') or fn:containsIgnoreCase(cat.name,'watch')}"><i class="fas fa-clock"></i></c:when>
                <c:when test="${fn:containsIgnoreCase(cat.name,'accessory') or fn:containsIgnoreCase(cat.name,'accessories')}"><i class="fas fa-plug"></i></c:when>
                <c:otherwise><i class="fas fa-microchip"></i></c:otherwise>
              </c:choose>
            </div>
            <div>
              <div class="cat-name">${cat.name}</div>
              <c:if test="${not empty cat.description}">
                <div class="cat-desc">${fn:substring(cat.description, 0, 60)}...</div>
              </c:if>
              <div class="cat-count mt-1">
                <i class="fas fa-box-open me-1"></i>${cat.productCount} products
              </div>
            </div>
          </a>
        </c:forEach>
      </div>
    </c:when>
    <c:otherwise>
      <div class="text-center py-5">
        <i class="fas fa-folder-open fa-4x text-muted mb-3"></i>
        <h4 style="color:#64748B;">No categories found</h4>
        <p style="color:#94A3B8;">Please check back later.</p>
      </div>
    </c:otherwise>
  </c:choose>
</div>

<jsp:include page="/WEB-INF/views/jsp/common/footer.jsp"/>
