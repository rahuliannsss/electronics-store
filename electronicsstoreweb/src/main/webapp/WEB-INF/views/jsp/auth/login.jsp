<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c"   uri="jakarta.tags.core"      %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt"       %>
<%@ taglib prefix="fn"  uri="jakarta.tags.functions"  %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <meta name="description" content="Login to ElectroStore – India's premium electronics destination."/>
  <title>Login | ElectroStore</title>
  <!-- Google Fonts -->
  <link rel="preconnect" href="https://fonts.googleapis.com"/>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet"/>
  <!-- Bootstrap 5 -->
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"/>
  <!-- Font Awesome 6 -->
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css"/>
  <!-- Site CSS -->
  <link rel="stylesheet" href="${ctx}/resources/css/style.css"/>
  <style>
    *, *::before, *::after { box-sizing: border-box; }
    body { margin: 0; font-family: 'Inter', sans-serif; min-height: 100vh; overflow: hidden; }

    /* ── Left Panel ─────────────────────────────── */
    .auth-left {
      background: linear-gradient(135deg, #0d1b3e 0%, #1a2d6b 40%, #0f3460 100%);
      min-height: 100vh;
      display: flex; flex-direction: column;
      align-items: center; justify-content: center;
      padding: 3rem 2.5rem; position: relative; overflow: hidden;
    }
    .auth-left::before {
      content: '';
      position: absolute; inset: 0;
      background: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='60' height='60'%3E%3Ccircle cx='30' cy='30' r='1.5' fill='rgba(255,255,255,0.06)'/%3E%3C/svg%3E") repeat;
      pointer-events: none;
    }
    .brand-logo-auth {
      font-size: 2rem; font-weight: 800; color: #fff;
      letter-spacing: -0.5px; margin-bottom: 0.25rem; position: relative; z-index: 1;
    }
    .brand-logo-auth span { color: #4fc3f7; }
    .auth-illustration {
      font-size: 6rem; margin: 2rem 0 1.5rem; position: relative; z-index: 1;
      animation: float 4s ease-in-out infinite;
    }
    @keyframes float {
      0%, 100% { transform: translateY(0); }
      50%       { transform: translateY(-14px); }
    }
    .auth-tagline {
      font-size: 1.6rem; font-weight: 700; color: #fff;
      text-align: center; margin-bottom: 0.5rem; position: relative; z-index: 1;
    }
    .auth-sub {
      color: rgba(255,255,255,0.6); text-align: center; font-size: 0.95rem;
      margin-bottom: 2rem; position: relative; z-index: 1;
    }
    .feature-list { list-style: none; padding: 0; margin: 0; position: relative; z-index: 1; }
    .feature-list li {
      display: flex; align-items: center; gap: 0.75rem;
      color: rgba(255,255,255,0.85); margin-bottom: 1rem; font-size: 0.95rem;
    }
    .feature-list li .fi-icon {
      width: 36px; height: 36px; border-radius: 10px;
      background: rgba(79,195,247,0.18); display: flex;
      align-items: center; justify-content: center; flex-shrink: 0;
      color: #4fc3f7; font-size: 1rem;
    }

    /* ── Right Panel ─────────────────────────────── */
    .auth-right {
      min-height: 100vh; background: #f0f4ff;
      display: flex; align-items: center; justify-content: center;
      padding: 2rem 1.5rem;
    }
    .login-card {
      background: rgba(255,255,255,0.78);
      backdrop-filter: blur(18px);
      -webkit-backdrop-filter: blur(18px);
      border: 1px solid rgba(255,255,255,0.55);
      border-radius: 24px;
      box-shadow: 0 20px 60px rgba(13,27,62,0.12);
      padding: 2.75rem 2.5rem;
      width: 100%; max-width: 440px;
    }
    .login-card-logo { font-size: 1.5rem; font-weight: 800; color: #0d1b3e; }
    .login-card-logo span { color: #1565c0; }
    .login-title  { font-size: 1.65rem; font-weight: 700; color: #0d1b3e; margin-top: 1rem; }
    .login-subtitle { color: #607d8b; font-size: 0.9rem; }
    .form-label   { font-weight: 600; font-size: 0.875rem; color: #37474f; margin-bottom: 0.4rem; }
    .input-icon-wrap { position: relative; }
    .input-icon-wrap .form-control { padding-left: 2.75rem; border-radius: 10px; border: 1.5px solid #e0e7ef; height: 48px; font-size: 0.95rem; transition: border-color 0.2s; }
    .input-icon-wrap .form-control:focus { border-color: #1565c0; box-shadow: 0 0 0 3px rgba(21,101,192,0.12); }
    .input-icon-wrap .field-icon { position: absolute; left: 0.9rem; top: 50%; transform: translateY(-50%); color: #90a4ae; font-size: 1rem; pointer-events: none; }
    .input-icon-wrap .eye-toggle { position: absolute; right: 0.9rem; top: 50%; transform: translateY(-50%); color: #90a4ae; font-size: 1rem; cursor: pointer; border: none; background: none; padding: 0; }
    .btn-login {
      width: 100%; height: 50px; border-radius: 12px; border: none;
      background: linear-gradient(135deg, #1565c0 0%, #1e88e5 100%);
      color: #fff; font-size: 1rem; font-weight: 700;
      letter-spacing: 0.3px; transition: all 0.25s; box-shadow: 0 4px 20px rgba(21,101,192,0.35);
    }
    .btn-login:hover { transform: translateY(-2px); box-shadow: 0 8px 28px rgba(21,101,192,0.45); background: linear-gradient(135deg, #0d47a1 0%, #1565c0 100%); }
    .divider { display: flex; align-items: center; gap: 0.75rem; color: #b0bec5; font-size: 0.85rem; margin: 1.25rem 0; }
    .divider::before, .divider::after { content: ''; flex: 1; height: 1px; background: #e0e7ef; }
    .register-link { text-align: center; font-size: 0.9rem; color: #607d8b; }
    .register-link a { color: #1565c0; font-weight: 600; text-decoration: none; }
    .register-link a:hover { text-decoration: underline; }
    .alert-auth { border-radius: 10px; padding: 0.75rem 1rem; font-size: 0.875rem; display: flex; align-items: center; gap: 0.5rem; }
    .form-check-label { font-size: 0.875rem; color: #546e7a; }
    .forgot-link { font-size: 0.875rem; color: #1565c0; text-decoration: none; font-weight: 500; }
    .forgot-link:hover { text-decoration: underline; }
    @media (max-width: 767.98px) {
      body { overflow: auto; }
      .auth-left { min-height: 280px; }
      .auth-illustration { font-size: 3.5rem; margin: 1rem 0; }
      .auth-tagline { font-size: 1.25rem; }
    }
  </style>
</head>
<body>
<div class="container-fluid g-0">
  <div class="row g-0" style="min-height:100vh;">

    <!-- ══ LEFT PANEL ══ -->
    <div class="col-md-6 auth-left d-none d-md-flex">
      <div class="text-center">
        <div class="brand-logo-auth"><i class="fas fa-bolt me-1"></i>Electro<span>Store</span></div>
        <div class="auth-illustration">🖥️</div>
        <h2 class="auth-tagline">Shop the Future, Today</h2>
        <p class="auth-sub">India's most trusted destination for premium electronics</p>
        <ul class="feature-list text-start">
          <li>
            <div class="fi-icon"><i class="fas fa-truck-fast"></i></div>
            <div><strong>Free Delivery</strong> on orders above ₹499</div>
          </li>
          <li>
            <div class="fi-icon"><i class="fas fa-shield-halved"></i></div>
            <div><strong>Secure Payment</strong> 256-bit encrypted checkout</div>
          </li>
          <li>
            <div class="fi-icon"><i class="fas fa-rotate-left"></i></div>
            <div><strong>Easy Returns</strong> 30-day hassle-free returns</div>
          </li>
          <li>
            <div class="fi-icon"><i class="fas fa-headset"></i></div>
            <div><strong>24/7 Support</strong> Expert help anytime</div>
          </li>
        </ul>
      </div>
    </div>

    <!-- ══ RIGHT PANEL ══ -->
    <div class="col-12 col-md-6 auth-right">
      <div class="login-card">

        <div class="login-card-logo"><i class="fas fa-bolt me-1"></i>Electro<span>Store</span></div>
        <h1 class="login-title mt-2">Welcome Back!</h1>
        <p class="login-subtitle">Sign in to your account to continue</p>

        <!-- Alert Messages -->
        <c:if test="${param.error != null}">
          <div class="alert alert-danger alert-auth mt-3" role="alert">
            <i class="fas fa-circle-exclamation"></i>
            <span>Invalid email or password. Please try again.</span>
          </div>
        </c:if>
        <c:if test="${param.logout != null}">
          <div class="alert alert-success alert-auth mt-3" role="alert">
            <i class="fas fa-circle-check"></i>
            <span>You have been logged out successfully.</span>
          </div>
        </c:if>
        <c:if test="${param.registered != null}">
          <div class="alert alert-success alert-auth mt-3" role="alert">
            <i class="fas fa-circle-check"></i>
            <span>Account created! Please log in.</span>
          </div>
        </c:if>

        <!-- Login Form -->
        <form action="${ctx}/login" method="POST" id="loginForm" class="mt-3" novalidate>
          <!-- CSRF -->
          <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>

          <!-- Email -->
          <div class="mb-3">
            <label for="email" class="form-label">Email Address</label>
            <div class="input-icon-wrap">
              <i class="fas fa-envelope field-icon"></i>
              <input type="email" id="email" name="email"
                     class="form-control" placeholder="you@example.com"
                     autocomplete="email" required/>
            </div>
          </div>

          <!-- Password -->
          <div class="mb-3">
            <label for="password" class="form-label">Password</label>
            <div class="input-icon-wrap">
              <i class="fas fa-lock field-icon"></i>
              <input type="password" id="password" name="password"
                     class="form-control" placeholder="Enter your password"
                     autocomplete="current-password" required/>
              <button type="button" class="eye-toggle" id="eyeToggle"
                      onclick="togglePasswordVisibility('password','eyeToggle')"
                      aria-label="Toggle password visibility">
                <i class="fas fa-eye" id="eyeToggleIcon"></i>
              </button>
            </div>
          </div>

          <!-- Remember Me + Forgot -->
          <div class="d-flex align-items-center justify-content-between mb-4">
            <div class="form-check">
              <input class="form-check-input" type="checkbox" id="rememberMe" name="remember-me"/>
              <label class="form-check-label" for="rememberMe">Remember me</label>
            </div>
            <a href="<c:url value='/forgot-password'/>" class="forgot-link">Forgot Password?</a>
          </div>

          <!-- Submit -->
          <button type="submit" class="btn-login" id="loginBtn">
            <i class="fas fa-right-to-bracket me-2"></i>Sign In
          </button>
        </form>

        <div class="divider">OR</div>

        <p class="register-link">
          New customer?
          <a href="<c:url value='/register'/>">Create Account <i class="fas fa-arrow-right ms-1"></i></a>
        </p>
      </div>
    </div>

  </div>
</div>

<!-- Scripts -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="${ctx}/resources/js/main.js"></script>
<script>
  function togglePasswordVisibility(inputId, btnId) {
    const input = document.getElementById(inputId);
    const icon  = document.getElementById(btnId + 'Icon');
    if (input.type === 'password') {
      input.type = 'text';
      icon.className = 'fas fa-eye-slash';
    } else {
      input.type = 'password';
      icon.className = 'fas fa-eye';
    }
  }
  // Simple shake on form error
  document.addEventListener('DOMContentLoaded', function () {
    const errAlert = document.querySelector('.alert-danger');
    if (errAlert) {
      const card = document.querySelector('.login-card');
      card.style.animation = 'shake 0.4s ease';
    }
  });
</script>
<style>
  @keyframes shake {
    0%,100%{transform:translateX(0)} 20%{transform:translateX(-8px)} 60%{transform:translateX(8px)}
  }
</style>
</body>
</html>
