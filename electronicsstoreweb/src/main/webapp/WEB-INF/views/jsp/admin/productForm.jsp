<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<c:set var="pageTitle" value="${empty product.id ? 'Add New Product' : 'Edit Product'}" scope="request"/>
<jsp:include page="/WEB-INF/views/jsp/admin/common/admin-header.jsp"/>

<div class="d-flex justify-content-between align-items-center mb-4 flex-wrap gap-2">
    <div>
        <h5 style="font-weight:700;margin:0;">${empty product.id ? 'Add New Product' : 'Edit Product: '.concat(product.name)}</h5>
        <p style="color:#64748B;font-size:.85rem;margin:0;">Fill in the product details below</p>
    </div>
    <a href="${pageContext.request.contextPath}/admin/products" class="btn btn-outline-secondary" style="border-radius:10px;font-weight:700;">
        <i class="fas fa-arrow-left me-2"></i>Back to Products
    </a>
</div>

<div style="background:#fff;border-radius:16px;padding:30px;box-shadow:0 2px 8px rgba(0,0,0,.06);">
    <form:form action="${pageContext.request.contextPath}/admin/products/save" method="post" modelAttribute="product">
        <form:hidden path="id"/>
        
        <div class="row g-4">
            <!-- Left Column: Basic Details -->
            <div class="col-md-8">
                <h6 style="font-weight:700;margin-bottom:20px;border-bottom:1px solid #E2E8F0;padding-bottom:10px;">Basic Information</h6>
                
                <div class="mb-3">
                    <label class="form-label" style="font-weight:600;font-size:.9rem;">Product Name <span class="text-danger">*</span></label>
                    <form:input path="name" cssClass="form-control" style="border-radius:10px;" required="true" placeholder="e.g. Apple iPhone 16 Pro"/>
                </div>
                
                <div class="row">
                    <div class="col-md-6 mb-3">
                        <label class="form-label" style="font-weight:600;font-size:.9rem;">SKU (Stock Keeping Unit) <span class="text-danger">*</span></label>
                        <form:input path="sku" cssClass="form-control" style="border-radius:10px;font-family:monospace;" required="true" placeholder="e.g. ELEC-001"/>
                    </div>
                    <div class="col-md-6 mb-3">
                        <label class="form-label" style="font-weight:600;font-size:.9rem;">Slug (URL segment)</label>
                        <form:input path="slug" cssClass="form-control" style="border-radius:10px;" placeholder="Auto-generated if left blank"/>
                    </div>
                </div>

                <div class="mb-3">
                    <label class="form-label" style="font-weight:600;font-size:.9rem;">Short Description</label>
                    <form:input path="shortDescription" cssClass="form-control" style="border-radius:10px;" placeholder="Brief summary for catalog view"/>
                </div>
                
                <div class="mb-3">
                    <label class="form-label" style="font-weight:600;font-size:.9rem;">Full Description</label>
                    <form:textarea path="description" cssClass="form-control" style="border-radius:10px;min-height:150px;" placeholder="Detailed product specifications and features..."/>
                </div>
                
                <h6 style="font-weight:700;margin-top:30px;margin-bottom:20px;border-bottom:1px solid #E2E8F0;padding-bottom:10px;">Media</h6>
                <div class="mb-3">
                    <label class="form-label" style="font-weight:600;font-size:.9rem;">Main Image URL <span class="text-danger">*</span></label>
                    <div class="input-group">
                        <span class="input-group-text" style="background:#F8FAFC;border-radius:10px 0 0 10px;"><i class="fas fa-link text-muted"></i></span>
                        <form:input path="mainImageUrl" cssClass="form-control" style="border-radius:0 10px 10px 0;" required="true" placeholder="https://example.com/image.jpg"/>
                    </div>
                    <small class="text-muted mt-1 d-block">Paste a direct link to the product image.</small>
                </div>
            </div>

            <!-- Right Column: Organization & Pricing -->
            <div class="col-md-4">
                <div style="background:#F8FAFC;padding:20px;border-radius:14px;border:1px solid #E2E8F0;margin-bottom:20px;">
                    <h6 style="font-weight:700;margin-bottom:20px;">Organization</h6>
                    
                    <div class="mb-3">
                        <label class="form-label" style="font-weight:600;font-size:.9rem;">Category <span class="text-danger">*</span></label>
                        <form:select path="categoryId" cssClass="form-select" style="border-radius:10px;" required="true">
                            <form:option value="" label="-- Select Category --"/>
                            <c:forEach var="cat" items="${categories}">
                                <form:option value="${cat.id}" label="${cat.name}"/>
                            </c:forEach>
                        </form:select>
                    </div>
                    
                    <div class="mb-3">
                        <label class="form-label" style="font-weight:600;font-size:.9rem;">Brand <span class="text-danger">*</span></label>
                        <form:select path="brandId" cssClass="form-select" style="border-radius:10px;" required="true">
                            <form:option value="" label="-- Select Brand --"/>
                            <c:forEach var="brand" items="${brands}">
                                <form:option value="${brand.id}" label="${brand.name}"/>
                            </c:forEach>
                        </form:select>
                    </div>
                </div>

                <div style="background:#F8FAFC;padding:20px;border-radius:14px;border:1px solid #E2E8F0;margin-bottom:20px;">
                    <h6 style="font-weight:700;margin-bottom:20px;">Pricing & Inventory</h6>
                    
                    <div class="mb-3">
                        <label class="form-label" style="font-weight:600;font-size:.9rem;">Regular Price (₹) <span class="text-danger">*</span></label>
                        <form:input path="regularPrice" type="number" step="0.01" cssClass="form-control" style="border-radius:10px;" required="true"/>
                    </div>
                    
                    <div class="mb-3">
                        <label class="form-label" style="font-weight:600;font-size:.9rem;">Sale Price (₹)</label>
                        <form:input path="salePrice" type="number" step="0.01" cssClass="form-control" style="border-radius:10px;" placeholder="Leave blank if no discount"/>
                    </div>
                    
                    <div class="mb-3">
                        <label class="form-label" style="font-weight:600;font-size:.9rem;">Stock Quantity <span class="text-danger">*</span></label>
                        <form:input path="stockQuantity" type="number" cssClass="form-control" style="border-radius:10px;" required="true"/>
                    </div>
                </div>

                <div style="background:#F8FAFC;padding:20px;border-radius:14px;border:1px solid #E2E8F0;">
                    <h6 style="font-weight:700;margin-bottom:20px;">Visibility</h6>
                    
                    <div class="form-check form-switch mb-2">
                        <form:checkbox path="active" cssClass="form-check-input" id="activeSwitch"/>
                        <label class="form-check-label" for="activeSwitch" style="font-weight:600;font-size:.9rem;">Active (Visible on store)</label>
                    </div>
                </div>
            </div>
        </div>

        <div class="d-flex justify-content-end gap-3 mt-4 pt-4" style="border-top:1px solid #E2E8F0;">
            <a href="${pageContext.request.contextPath}/admin/products" class="btn btn-light" style="border-radius:10px;font-weight:600;padding:10px 20px;">Cancel</a>
            <button type="submit" class="btn btn-primary" style="border-radius:10px;font-weight:700;padding:10px 30px;">
                <i class="fas fa-save me-2"></i>Save Product
            </button>
        </div>
    </form:form>
</div>

<jsp:include page="/WEB-INF/views/jsp/admin/common/admin-footer.jsp"/>
