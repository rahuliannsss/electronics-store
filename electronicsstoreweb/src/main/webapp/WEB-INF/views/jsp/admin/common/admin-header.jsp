<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard — ElectronicsHub</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body { margin: 0; font-family: 'Poppins', sans-serif; background: #F1F5F9; }
    </style>
</head>
<body>

<%-- Admin Sidebar --%>
<nav class="admin-sidebar" id="adminSidebar">
    <div class="admin-sidebar-logo">
        <i class="fas fa-bolt" style="color:#F59E0B;"></i>
        <span>ElectronicsHub</span><br>
        <span style="font-size:.65rem;color:#475569;font-weight:400;">Admin Panel</span>
    </div>
    <div style="padding:16px 0;">
        <a href="${pageContext.request.contextPath}/admin/dashboard" class="admin-nav-link ${activeAdminMenu == 'dashboard' ? 'active' : ''}">
            <i class="fas fa-tachometer-alt fa-fw"></i> Dashboard
        </a>
        <a href="${pageContext.request.contextPath}/admin/products" class="admin-nav-link ${activeAdminMenu == 'products' ? 'active' : ''}">
            <i class="fas fa-box fa-fw"></i> Products
        </a>
        <a href="${pageContext.request.contextPath}/admin/categories" class="admin-nav-link ${activeAdminMenu == 'categories' ? 'active' : ''}">
            <i class="fas fa-th-large fa-fw"></i> Categories
        </a>
        <a href="${pageContext.request.contextPath}/admin/orders" class="admin-nav-link ${activeAdminMenu == 'orders' ? 'active' : ''}">
            <i class="fas fa-shopping-bag fa-fw"></i> Orders
        </a>
        <a href="${pageContext.request.contextPath}/admin/customers" class="admin-nav-link ${activeAdminMenu == 'customers' ? 'active' : ''}">
            <i class="fas fa-users fa-fw"></i> Customers
        </a>
        <div style="border-top:1px solid rgba(255,255,255,.06);margin:8px 0;"></div>
        <a href="${pageContext.request.contextPath}/" class="admin-nav-link">
            <i class="fas fa-globe fa-fw"></i> View Store
        </a>
        <a href="${pageContext.request.contextPath}/auth/logout" class="admin-nav-link" style="color:#EF4444;">
            <i class="fas fa-sign-out-alt fa-fw"></i> Logout
        </a>
    </div>
</nav>

<div class="admin-content">
    <%-- Admin Topbar --%>
    <div class="admin-topbar">
        <div class="d-flex align-items-center gap-3">
            <button id="sidebarToggle" onclick="document.getElementById('adminSidebar').classList.toggle('open')"
                    style="background:none;border:none;font-size:1.2rem;cursor:pointer;color:#0F172A;display:none;"
                    class="d-lg-none">
                <i class="fas fa-bars"></i>
            </button>
            <h6 style="margin:0;font-weight:700;color:#0F172A;">${pageTitle != null ? pageTitle : 'Dashboard'}</h6>
        </div>
        <div class="d-flex align-items-center gap-3">
            <span style="font-size:.875rem;color:#64748B;">
                <i class="fas fa-user-shield me-1"></i>Admin
            </span>
            <a href="${pageContext.request.contextPath}/" style="font-size:.85rem;color:#2563EB;text-decoration:none;">
                <i class="fas fa-external-link-alt me-1"></i>View Store
            </a>
        </div>
    </div>
    <div style="padding:24px;">
