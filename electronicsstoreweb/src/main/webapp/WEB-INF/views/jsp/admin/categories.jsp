<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Admin - Categories" scope="request"/>
<jsp:include page="/WEB-INF/views/jsp/admin/adminHeader.jsp"/>

<div class="admin-layout">
  <jsp:include page="/WEB-INF/views/jsp/admin/adminSidebar.jsp"/>

  <main class="admin-main">
    <div class="admin-topbar d-flex justify-content-between align-items-center mb-4">
      <div>
        <h1 class="admin-page-title mb-0"><i class="fas fa-folder-open me-2 text-primary"></i>Categories</h1>
        <p class="text-muted mb-0">Manage product categories</p>
      </div>
      <button class="btn btn-primary" onclick="alert('Category creation not implemented yet')">
        <i class="fas fa-plus me-2"></i>Add Category
      </button>
    </div>

    <!-- Alerts -->
    <c:if test="${not empty successMessage}">
      <div class="alert alert-success alert-dismissible fade show"><i class="fas fa-check-circle me-2"></i>${successMessage}<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
    </c:if>
    <c:if test="${not empty errorMessage}">
      <div class="alert alert-danger alert-dismissible fade show"><i class="fas fa-exclamation-circle me-2"></i>${errorMessage}<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
    </c:if>

    <!-- Categories Table -->
    <div class="card shadow-sm">
      <div class="card-body p-0">
        <div class="table-responsive">
          <table class="table table-hover align-middle mb-0">
            <thead style="background:#F8FAFC;">
              <tr>
                <th class="px-4 py-3">ID</th>
                <th class="py-3">Name</th>
                <th class="py-3">Slug</th>
                <th class="py-3">Description</th>
                <th class="py-3">Products</th>
                <th class="py-3 text-center">Actions</th>
              </tr>
            </thead>
            <tbody>
              <c:choose>
                <c:when test="${not empty categories}">
                  <c:forEach var="category" items="${categories}">
                    <tr>
                      <td class="px-4 text-muted">#${category.id}</td>
                      <td class="fw-600">${category.name}</td>
                      <td class="text-muted">${category.slug}</td>
                      <td>
                        <c:choose>
                            <c:when test="${not empty category.description}">${category.description}</c:when>
                            <c:otherwise><span class="text-muted fst-italic">No description</span></c:otherwise>
                        </c:choose>
                      </td>
                      <td>
                          <span class="badge bg-info text-dark">${category.productCount}</span>
                      </td>
                      <td class="text-center">
                        <button class="btn btn-sm btn-outline-primary me-1" onclick="alert('Edit category not implemented yet')" title="Edit">
                          <i class="fas fa-edit"></i>
                        </button>
                        <button class="btn btn-sm btn-outline-danger" onclick="alert('Delete category not implemented yet')" title="Delete">
                          <i class="fas fa-trash-alt"></i>
                        </button>
                      </td>
                    </tr>
                  </c:forEach>
                </c:when>
                <c:otherwise>
                  <tr>
                    <td colspan="6" class="text-center py-5 text-muted">
                      <i class="fas fa-folder-open fa-3x mb-3 d-block"></i>No categories found.
                    </td>
                  </tr>
                </c:otherwise>
              </c:choose>
            </tbody>
          </table>
        </div>
      </div>
    </div>
  </main>
</div>

<jsp:include page="/WEB-INF/views/jsp/admin/adminFooter.jsp"/>
