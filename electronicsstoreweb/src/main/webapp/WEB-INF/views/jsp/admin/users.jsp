<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="Admin - Customers" scope="request"/>
<jsp:include page="/WEB-INF/views/jsp/admin/adminHeader.jsp"/>

<div class="admin-layout">
  <jsp:include page="/WEB-INF/views/jsp/admin/adminSidebar.jsp"/>

  <main class="admin-main">
    <div class="admin-topbar d-flex justify-content-between align-items-center mb-4">
      <div>
        <h1 class="admin-page-title mb-0"><i class="fas fa-users me-2 text-primary"></i>Customers</h1>
        <p class="text-muted mb-0">${totalElements} registered customers</p>
      </div>
    </div>

    <!-- Alerts -->
    <c:if test="${not empty successMessage}">
      <div class="alert alert-success alert-dismissible fade show"><i class="fas fa-check-circle me-2"></i>${successMessage}<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
    </c:if>
    <c:if test="${not empty errorMessage}">
      <div class="alert alert-danger alert-dismissible fade show"><i class="fas fa-exclamation-circle me-2"></i>${errorMessage}<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
    </c:if>

    <!-- Customers Table -->
    <div class="card shadow-sm">
      <div class="card-body p-0">
        <div class="table-responsive">
          <table class="table table-hover align-middle mb-0">
            <thead style="background:#F8FAFC;">
              <tr>
                <th class="px-4 py-3">ID</th>
                <th class="py-3">Name</th>
                <th class="py-3">Email</th>
                <th class="py-3">Phone</th>
                <th class="py-3">Role</th>
                <th class="py-3">Status</th>
                <th class="py-3">Joined</th>
                <th class="py-3 text-center">Actions</th>
              </tr>
            </thead>
            <tbody>
              <c:choose>
                <c:when test="${not empty customers.content}">
                  <c:forEach var="customer" items="${customers.content}">
                    <tr id="customer-row-${customer.id}">
                      <td class="px-4 text-muted">#${customer.id}</td>
                      <td>
                        <div class="d-flex align-items-center gap-2">
                          <div style="width:36px;height:36px;border-radius:50%;background:linear-gradient(135deg,#2563EB,#7C3AED);display:flex;align-items:center;justify-content:center;color:#fff;font-weight:700;font-size:.9rem;flex-shrink:0;">
                            ${fn:toUpperCase(fn:substring(customer.firstName,0,1))}
                          </div>
                          <div>
                            <div class="fw-600">${customer.firstName} ${customer.lastName}</div>
                          </div>
                        </div>
                      </td>
                      <td>${customer.email}</td>
                      <td>${not empty customer.phone ? customer.phone : '-'}</td>
                      <td>
                        <c:choose>
                          <c:when test="${customer.role == 'ROLE_ADMIN'}">
                            <span class="badge bg-danger">Admin</span>
                          </c:when>
                          <c:when test="${customer.role == 'ROLE_MANAGER'}">
                            <span class="badge bg-warning text-dark">Manager</span>
                          </c:when>
                          <c:otherwise>
                            <span class="badge bg-primary">Customer</span>
                          </c:otherwise>
                        </c:choose>
                      </td>
                      <td>
                        <c:choose>
                          <c:when test="${customer.active}">
                            <span class="badge bg-success">Active</span>
                          </c:when>
                          <c:otherwise>
                            <span class="badge bg-secondary">Inactive</span>
                          </c:otherwise>
                        </c:choose>
                      </td>
                      <td>${customer.createdAt}</td>
                      <td class="text-center">
                        <c:if test="${customer.role != 'ROLE_ADMIN'}">
                          <button class="btn btn-sm btn-outline-danger"
                                  onclick="deactivateUser(${customer.id})"
                                  id="deactivateBtn-${customer.id}"
                                  title="Deactivate">
                            <i class="fas fa-user-slash"></i>
                          </button>
                        </c:if>
                      </td>
                    </tr>
                  </c:forEach>
                </c:when>
                <c:otherwise>
                  <tr>
                    <td colspan="8" class="text-center py-5 text-muted">
                      <i class="fas fa-users fa-3x mb-3 d-block"></i>No customers found.
                    </td>
                  </tr>
                </c:otherwise>
              </c:choose>
            </tbody>
          </table>
        </div>
      </div>
    </div>

    <!-- Pagination -->
    <c:if test="${totalPages > 1}">
      <nav class="mt-4">
        <ul class="pagination justify-content-center">
          <c:if test="${currentPage > 0}">
            <li class="page-item"><a class="page-link" href="?page=${currentPage-1}"><i class="fas fa-chevron-left"></i></a></li>
          </c:if>
          <c:forEach begin="0" end="${totalPages-1}" var="p">
            <c:if test="${p >= currentPage-2 and p <= currentPage+2}">
              <li class="page-item ${p == currentPage ? 'active' : ''}">
                <a class="page-link" href="?page=${p}">${p+1}</a>
              </li>
            </c:if>
          </c:forEach>
          <c:if test="${currentPage < totalPages-1}">
            <li class="page-item"><a class="page-link" href="?page=${currentPage+1}"><i class="fas fa-chevron-right"></i></a></li>
          </c:if>
        </ul>
      </nav>
    </c:if>
  </main>
</div>

<script>
function deactivateUser(id) {
  if (!confirm('Are you sure you want to deactivate this user?')) return;
  const csrf = document.querySelector('meta[name="_csrf"]').content;
  const csrfHeader = document.querySelector('meta[name="_csrf_header"]').content;
  fetch(`${pageContext.request.contextPath}/admin/users/${id}/deactivate`, {
    method: 'POST', headers: { [csrfHeader]: csrf }
  })
  .then(r => r.json())
  .then(data => {
    if (data.success) {
      document.getElementById('deactivateBtn-' + id).disabled = true;
      const row = document.getElementById('customer-row-' + id);
      if (row) row.style.opacity = '0.5';
    } else { alert('Error: ' + data.error); }
  });
}
</script>

<jsp:include page="/WEB-INF/views/jsp/admin/adminFooter.jsp"/>
