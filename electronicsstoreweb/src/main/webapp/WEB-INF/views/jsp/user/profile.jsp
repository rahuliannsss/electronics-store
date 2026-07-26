<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="My Profile" scope="request"/>
<jsp:include page="/WEB-INF/views/jsp/common/header.jsp"/>

<div class="container py-4">
    <div class="row g-4">
        <!-- ====== SIDEBAR ====== -->
        <div class="col-lg-3">
            <div style="background:#fff;border-radius:16px;padding:24px;box-shadow:0 2px 8px rgba(0,0,0,.06);text-align:center;margin-bottom:16px;">
                <div style="width:80px;height:80px;background:linear-gradient(135deg,#2563EB,#7C3AED);border-radius:50%;display:flex;align-items:center;justify-content:center;font-size:2rem;color:#fff;font-weight:700;margin:0 auto 12px;">
                    ${not empty customer.profileImageUrl ? '<img src="${customer.profileImageUrl}" style="width:80px;height:80px;border-radius:50%;object-fit:cover;">' : customer.firstName.charAt(0).concat(customer.lastName.charAt(0))}
                </div>
                <h5 style="font-weight:700;margin:0;">${customer.fullName}</h5>
                <p style="color:#64748B;font-size:.85rem;margin:4px 0;">${customer.email}</p>
                <span style="background:#DBEAFE;color:#1E40AF;padding:3px 12px;border-radius:6px;font-size:.75rem;font-weight:700;">CUSTOMER</span>
            </div>
            <div style="background:#fff;border-radius:16px;padding:16px;box-shadow:0 2px 8px rgba(0,0,0,.06);">
                <c:forEach var="link" items="${[['fa-user','profile','My Profile'],['fa-shopping-bag','orders','My Orders'],['fa-map-marker-alt','addresses','My Addresses'],['fa-heart','wishlist','My Wishlist'],['fa-lock','password','Change Password']]}">
                    <%-- Can't use c:forEach for array literals easily, so use hardcoded links --%>
                </c:forEach>
                <a href="${pageContext.request.contextPath}/profile" class="admin-nav-link active">
                    <i class="fas fa-user fa-fw"></i> My Profile
                </a>
                <a href="${pageContext.request.contextPath}/orders" class="admin-nav-link">
                    <i class="fas fa-shopping-bag fa-fw"></i> My Orders
                </a>
                <a href="${pageContext.request.contextPath}/wishlist" class="admin-nav-link">
                    <i class="fas fa-heart fa-fw"></i> My Wishlist
                </a>
                <a href="${pageContext.request.contextPath}/profile/addresses" class="admin-nav-link">
                    <i class="fas fa-map-marker-alt fa-fw"></i> Addresses
                </a>
                <a href="${pageContext.request.contextPath}/auth/logout" class="admin-nav-link" style="color:#EF4444;">
                    <i class="fas fa-sign-out-alt fa-fw"></i> Sign Out
                </a>
            </div>
        </div>

        <!-- ====== PROFILE FORM ====== -->
        <div class="col-lg-9">
            <!-- Success / Error messages -->
            <c:if test="${not empty successMessage}">
                <div class="alert alert-success mb-3 d-flex align-items-center gap-2" style="border-radius:12px;border:none;background:#D1FAE5;color:#065F46;font-weight:600;">
                    <i class="fas fa-check-circle"></i> ${successMessage}
                </div>
            </c:if>
            <c:if test="${not empty errorMessage}">
                <div class="alert alert-danger mb-3 d-flex align-items-center gap-2" style="border-radius:12px;border:none;background:#FEE2E2;color:#991B1B;font-weight:600;">
                    <i class="fas fa-exclamation-circle"></i> ${errorMessage}
                </div>
            </c:if>

            <!-- Personal Info -->
            <div style="background:#fff;border-radius:16px;padding:28px;box-shadow:0 2px 8px rgba(0,0,0,.06);margin-bottom:20px;">
                <div class="d-flex justify-content-between align-items-center mb-4">
                    <h5 style="font-weight:700;margin:0;"><i class="fas fa-user me-2 text-primary"></i>Personal Information</h5>
                </div>
                <form action="${pageContext.request.contextPath}/profile/update" method="POST">
                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label fw-bold">First Name</label>
                            <input type="text" name="firstName" value="${customer.firstName}" class="form-control" style="border-radius:10px;" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label fw-bold">Last Name</label>
                            <input type="text" name="lastName" value="${customer.lastName}" class="form-control" style="border-radius:10px;" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label fw-bold">Email Address</label>
                            <input type="email" value="${customer.email}" class="form-control" style="border-radius:10px;background:#F8FAFC;" readonly>
                            <small style="color:#94A3B8;">Email cannot be changed.</small>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label fw-bold">Phone Number</label>
                            <input type="tel" name="phone" value="${customer.phone}" class="form-control" style="border-radius:10px;">
                        </div>
                        <div class="col-md-6">
                            <label class="form-label fw-bold">Date of Birth</label>
                            <input type="date" name="dateOfBirth" value="${customer.dateOfBirth}" class="form-control" style="border-radius:10px;">
                        </div>
                        <div class="col-md-6">
                            <label class="form-label fw-bold">Gender</label>
                            <select name="gender" class="form-select" style="border-radius:10px;">
                                <option value="">Select</option>
                                <option value="MALE"   ${customer.gender == 'MALE' ? 'selected' : ''}>Male</option>
                                <option value="FEMALE" ${customer.gender == 'FEMALE' ? 'selected' : ''}>Female</option>
                                <option value="OTHER"  ${customer.gender == 'OTHER' ? 'selected' : ''}>Other</option>
                            </select>
                        </div>
                        <div class="col-12">
                            <button type="submit" class="btn btn-primary" style="border-radius:10px;padding:10px 28px;">
                                <i class="fas fa-save me-2"></i>Save Changes
                            </button>
                        </div>
                    </div>
                </form>
            </div>

            <!-- Change Password -->
            <div style="background:#fff;border-radius:16px;padding:28px;box-shadow:0 2px 8px rgba(0,0,0,.06);">
                <h5 style="font-weight:700;margin-bottom:20px;"><i class="fas fa-lock me-2 text-primary"></i>Change Password</h5>
                <form action="${pageContext.request.contextPath}/profile/change-password" method="POST">
                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                    <div class="row g-3">
                        <div class="col-md-12">
                            <label class="form-label fw-bold">Current Password</label>
                            <input type="password" name="oldPassword" class="form-control" style="border-radius:10px;" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label fw-bold">New Password</label>
                            <input type="password" name="newPassword" id="newPwd" class="form-control" style="border-radius:10px;" required minlength="6">
                        </div>
                        <div class="col-md-6">
                            <label class="form-label fw-bold">Confirm New Password</label>
                            <input type="password" id="confirmPwd" class="form-control" style="border-radius:10px;" required>
                        </div>
                        <div class="col-12">
                            <button type="submit" onclick="return validatePwd()" class="btn" style="background:#7C3AED;color:#fff;border-radius:10px;padding:10px 28px;font-weight:700;">
                                <i class="fas fa-lock me-2"></i>Update Password
                            </button>
                        </div>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

<script>
function validatePwd() {
    const n = document.getElementById('newPwd').value;
    const c = document.getElementById('confirmPwd').value;
    if (n !== c) { showToast('Passwords do not match!', 'error'); return false; }
    return true;
}
</script>

<jsp:include page="/WEB-INF/views/jsp/common/footer.jsp"/>
