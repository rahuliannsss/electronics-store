<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c"   uri="jakarta.tags.core"     %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt"      %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <meta name="description" content="Reset your ElectroStore account password."/>
  <title>Forgot Password | ElectroStore</title>
  <link rel="preconnect" href="https://fonts.googleapis.com"/>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet"/>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"/>
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css"/>
  <link rel="stylesheet" href="${ctx}/resources/css/style.css"/>
  <style>
    *, *::before, *::after { box-sizing: border-box; }
    body {
      margin: 0; font-family: 'Inter', sans-serif;
      min-height: 100vh; display: flex; align-items: center; justify-content: center;
      background: linear-gradient(135deg, #e8eaf6 0%, #e3f2fd 50%, #e8f5e9 100%);
    }
    .fp-card {
      background: #fff;
      border-radius: 28px;
      box-shadow: 0 24px 64px rgba(13,27,62,0.1);
      padding: 3rem 2.75rem;
      width: 100%; max-width: 440px;
      text-align: center;
    }
    .lock-icon-wrap {
      width: 88px; height: 88px; border-radius: 50%;
      background: linear-gradient(135deg, #e3f2fd, #bbdefb);
      display: flex; align-items: center; justify-content: center;
      margin: 0 auto 1.75rem;
      animation: lockBounce 2.4s ease-in-out infinite;
      box-shadow: 0 8px 24px rgba(21,101,192,0.2);
    }
    .lock-icon-wrap i { font-size: 2.5rem; color: #1565c0; }
    @keyframes lockBounce {
      0%,100% { transform: rotate(0deg) scale(1); }
      25%     { transform: rotate(-8deg) scale(1.05); }
      75%     { transform: rotate(8deg) scale(1.05); }
    }
    .fp-logo  { font-size: 1.35rem; font-weight: 800; color: #0d1b3e; margin-bottom: 1.5rem; }
    .fp-logo span { color: #1565c0; }
    .fp-title { font-size: 1.65rem; font-weight: 700; color: #0d1b3e; margin-bottom: 0.5rem; }
    .fp-sub   { color: #607d8b; font-size: 0.93rem; margin-bottom: 1.75rem; line-height: 1.55; }
    .form-label { font-weight: 600; font-size: 0.875rem; color: #37474f; text-align: left; display: block; margin-bottom: 0.4rem; }
    .input-icon-wrap { position: relative; }
    .input-icon-wrap .field-icon { position: absolute; left: 0.9rem; top: 50%; transform: translateY(-50%); color: #90a4ae; }
    .input-icon-wrap .form-control { padding-left: 2.75rem; border-radius: 12px; border: 1.5px solid #e0e7ef; height: 50px; font-size: 0.95rem; }
    .input-icon-wrap .form-control:focus { border-color: #1565c0; box-shadow: 0 0 0 3px rgba(21,101,192,0.12); }
    .btn-reset {
      width: 100%; height: 50px; border-radius: 12px; border: none;
      background: linear-gradient(135deg, #1565c0, #1e88e5);
      color: #fff; font-size: 1rem; font-weight: 700;
      transition: all 0.25s; box-shadow: 0 4px 18px rgba(21,101,192,0.32);
      margin-top: 1.25rem;
    }
    .btn-reset:hover { transform: translateY(-2px); box-shadow: 0 8px 28px rgba(21,101,192,0.42); }
    .back-link { display: inline-flex; align-items: center; gap: 0.4rem; margin-top: 1.25rem; color: #1565c0; font-size: 0.9rem; font-weight: 500; text-decoration: none; }
    .back-link:hover { text-decoration: underline; }
    .success-box {
      background: #e8f5e9; border: 1px solid #a5d6a7; border-radius: 14px;
      padding: 1.25rem 1.5rem; font-size: 0.9rem; color: #2e7d32;
      display: flex; align-items: flex-start; gap: 0.75rem; text-align: left; margin-bottom: 1.5rem;
    }
  </style>
</head>
<body>
  <div class="fp-card">
    <div class="fp-logo"><i class="fas fa-bolt me-1"></i>Electro<span>Store</span></div>

    <div class="lock-icon-wrap">
      <i class="fas fa-lock"></i>
    </div>

    <h1 class="fp-title">Forgot Password?</h1>
    <p class="fp-sub">Enter your registered email and we'll send you a secure password reset link.</p>

    <!-- Success State -->
    <c:if test="${param.sent != null}">
      <div class="success-box">
        <i class="fas fa-circle-check" style="color:#43a047;font-size:1.1rem;margin-top:2px;flex-shrink:0;"></i>
        <span>If this email is registered, you will receive a password reset link shortly. Please check your inbox and spam folder.</span>
      </div>
    </c:if>

    <c:if test="${empty param.sent}">
      <form action="${ctx}/forgot-password" method="POST" id="forgotForm" novalidate>
        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>

        <div class="mb-3 text-start">
          <label for="fpEmail" class="form-label">Email Address</label>
          <div class="input-icon-wrap">
            <i class="fas fa-envelope field-icon"></i>
            <input type="email" id="fpEmail" name="email" class="form-control"
                   placeholder="you@example.com" required autocomplete="email"/>
          </div>
        </div>

        <button type="submit" class="btn-reset" id="resetBtn">
          <i class="fas fa-paper-plane me-2"></i>Send Reset Link
        </button>
      </form>
    </c:if>

    <a href="<c:url value='/login'/>" class="back-link">
      <i class="fas fa-arrow-left"></i> Back to Login
    </a>
  </div>

  <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
  <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
  <script src="${ctx}/resources/js/main.js"></script>
  <script>
    document.getElementById('forgotForm') && document.getElementById('forgotForm').addEventListener('submit', function () {
      const btn = document.getElementById('resetBtn');
      btn.disabled = true;
      btn.innerHTML = '<i class="fas fa-spinner fa-spin me-2"></i>Sending...';
    });
  </script>
</body>
</html>
