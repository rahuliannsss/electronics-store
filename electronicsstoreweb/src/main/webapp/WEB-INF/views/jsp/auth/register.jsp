<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c"   uri="jakarta.tags.core"     %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt"      %>
<%@ taglib prefix="fn"  uri="jakarta.tags.functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <meta name="description" content="Create your ElectroStore account and start shopping premium electronics."/>
  <title>Create Account | ElectroStore</title>
  <link rel="preconnect" href="https://fonts.googleapis.com"/>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet"/>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"/>
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css"/>
  <link rel="stylesheet" href="${ctx}/resources/css/style.css"/>
  <style>
    *, *::before, *::after { box-sizing: border-box; }
    body { margin: 0; font-family: 'Inter', sans-serif; min-height: 100vh; }

    /* ── Left Panel (Form) ─────────────────────── */
    .auth-left-form {
      min-height: 100vh; background: #f0f4ff;
      display: flex; align-items: flex-start; justify-content: center;
      padding: 2.5rem 1.5rem; overflow-y: auto;
    }
    .register-card {
      background: rgba(255,255,255,0.82);
      backdrop-filter: blur(18px);
      border: 1px solid rgba(255,255,255,0.6);
      border-radius: 24px;
      box-shadow: 0 20px 60px rgba(13,27,62,0.1);
      padding: 2.5rem 2.25rem;
      width: 100%; max-width: 480px;
    }
    .reg-logo  { font-size: 1.4rem; font-weight: 800; color: #0d1b3e; }
    .reg-logo span { color: #1565c0; }
    .reg-title { font-size: 1.55rem; font-weight: 700; color: #0d1b3e; margin: 0.8rem 0 0.25rem; }
    .reg-sub   { color: #607d8b; font-size: 0.875rem; margin-bottom: 1.25rem; }
    .form-label { font-weight: 600; font-size: 0.85rem; color: #37474f; margin-bottom: 0.35rem; }
    .form-control, .form-select {
      border-radius: 10px; border: 1.5px solid #e0e7ef; height: 46px; font-size: 0.9rem;
      transition: border-color 0.2s;
    }
    .form-control:focus, .form-select:focus {
      border-color: #1565c0; box-shadow: 0 0 0 3px rgba(21,101,192,0.12);
    }
    .input-icon-wrap { position: relative; }
    .input-icon-wrap .field-icon { position: absolute; left: 0.9rem; top: 50%; transform: translateY(-50%); color: #90a4ae; font-size: 0.95rem; pointer-events: none; }
    .input-icon-wrap .form-control { padding-left: 2.6rem; }
    .input-icon-wrap .eye-toggle { position: absolute; right: 0.85rem; top: 50%; transform: translateY(-50%); border: none; background: none; color: #90a4ae; cursor: pointer; padding: 0; }

    /* Strength meter */
    .strength-bar-wrap { height: 4px; background: #e0e7ef; border-radius: 4px; margin-top: 6px; overflow: hidden; }
    .strength-bar { height: 100%; border-radius: 4px; width: 0%; transition: width 0.3s, background 0.3s; }
    .strength-label { font-size: 0.75rem; margin-top: 4px; font-weight: 500; }

    /* Match indicator */
    .match-icon { position: absolute; right: 2.6rem; top: 50%; transform: translateY(-50%); font-size: 1rem; }

    /* Register button */
    .btn-register {
      width: 100%; height: 50px; border-radius: 12px; border: none;
      background: linear-gradient(135deg, #1565c0 0%, #1e88e5 100%);
      color: #fff; font-size: 1rem; font-weight: 700;
      transition: all 0.25s; box-shadow: 0 4px 20px rgba(21,101,192,0.32);
    }
    .btn-register:hover { transform: translateY(-2px); box-shadow: 0 8px 28px rgba(21,101,192,0.42); }
    .login-link-row { text-align: center; font-size: 0.9rem; color: #607d8b; margin-top: 1rem; }
    .login-link-row a { color: #1565c0; font-weight: 600; text-decoration: none; }
    .login-link-row a:hover { text-decoration: underline; }

    /* ── Right Panel ─────────────────────────────── */
    .auth-right-panel {
      background: linear-gradient(135deg, #0d1b3e 0%, #1a2d6b 45%, #0f3460 100%);
      min-height: 100vh; display: flex; flex-direction: column;
      align-items: center; justify-content: center;
      padding: 3rem 2.5rem; position: relative; overflow: hidden;
    }
    .auth-right-panel::before {
      content: '';
      position: absolute; inset: 0;
      background: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='60' height='60'%3E%3Ccircle cx='30' cy='30' r='1.5' fill='rgba(255,255,255,0.06)'/%3E%3C/svg%3E") repeat;
    }
    .rp-emoji { font-size: 5.5rem; animation: float 4s ease-in-out infinite; position: relative; z-index: 1; }
    @keyframes float { 0%,100%{transform:translateY(0)} 50%{transform:translateY(-14px)} }
    .rp-title { font-size: 1.6rem; font-weight: 700; color: #fff; text-align: center; margin-top: 1.5rem; position: relative; z-index: 1; }
    .rp-sub   { color: rgba(255,255,255,0.6); text-align: center; font-size: 0.9rem; position: relative; z-index: 1; margin-bottom: 2rem; }
    .rp-feature { display: flex; align-items: center; gap: 0.75rem; color: rgba(255,255,255,0.85); margin-bottom: 1rem; font-size: 0.92rem; position: relative; z-index: 1; }
    .rp-feature-icon { width: 36px; height: 36px; border-radius: 10px; background: rgba(79,195,247,0.18); display: flex; align-items: center; justify-content: center; flex-shrink: 0; color: #4fc3f7; }
    .alert-auth { border-radius: 10px; font-size: 0.875rem; }
  </style>
</head>
<body>
<div class="container-fluid g-0">
  <div class="row g-0" style="min-height:100vh;">

    <!-- ══ LEFT PANEL – FORM ══ -->
    <div class="col-12 col-md-7 auth-left-form">
      <div class="register-card">
        <div class="reg-logo"><i class="fas fa-bolt me-1"></i>Electro<span>Store</span></div>
        <h1 class="reg-title">Create Your Account</h1>
        <p class="reg-sub">Join millions of happy shoppers</p>

        <!-- Alerts -->
        <c:if test="${not empty registrationError}">
          <div class="alert alert-danger alert-auth" role="alert">
            <i class="fas fa-circle-exclamation me-2"></i><c:out value="${registrationError}"/>
          </div>
        </c:if>
        <c:if test="${not empty registrationSuccess}">
          <div class="alert alert-success alert-auth" role="alert">
            <i class="fas fa-circle-check me-2"></i><c:out value="${registrationSuccess}"/>
          </div>
        </c:if>
        <c:if test="${not empty errors}">
          <div class="alert alert-warning alert-auth" role="alert">
            <i class="fas fa-triangle-exclamation me-2"></i><c:out value="${errors}"/>
          </div>
        </c:if>

        <form action="${ctx}/register" method="POST" id="registerForm" novalidate>
          <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>

          <!-- First + Last Name -->
          <div class="row g-2 mb-3">
            <div class="col-6">
              <label for="firstName" class="form-label">First Name</label>
              <input type="text" id="firstName" name="firstName" class="form-control"
                     placeholder="John" required/>
            </div>
            <div class="col-6">
              <label for="lastName" class="form-label">Last Name</label>
              <input type="text" id="lastName" name="lastName" class="form-control"
                     placeholder="Doe" required/>
            </div>
          </div>

          <!-- Email -->
          <div class="mb-3">
            <label for="regEmail" class="form-label">Email Address</label>
            <div class="input-icon-wrap">
              <i class="fas fa-envelope field-icon"></i>
              <input type="email" id="regEmail" name="email" class="form-control"
                     placeholder="you@example.com" required/>
            </div>
          </div>

          <!-- Phone -->
          <div class="mb-3">
            <label for="phone" class="form-label">Phone Number</label>
            <div class="input-icon-wrap">
              <i class="fas fa-phone field-icon"></i>
              <input type="tel" id="phone" name="phone" class="form-control"
                     placeholder="+91 98765 43210" pattern="[0-9+\s\-]{7,15}"/>
            </div>
          </div>

          <!-- Password -->
          <div class="mb-3">
            <label for="regPassword" class="form-label">Password</label>
            <div class="input-icon-wrap">
              <i class="fas fa-lock field-icon"></i>
              <input type="password" id="regPassword" name="password" class="form-control"
                     placeholder="Min 8 characters" required
                     oninput="checkPasswordStrength(this.value)"
                     autocomplete="new-password"/>
              <button type="button" class="eye-toggle" onclick="togglePwd('regPassword','eyeReg')"
                      id="eyeRegBtn" aria-label="Toggle password">
                <i class="fas fa-eye" id="eyeReg"></i>
              </button>
            </div>
            <div class="strength-bar-wrap mt-1"><div class="strength-bar" id="strengthBar"></div></div>
            <div class="strength-label" id="strengthLabel" style="color:#90a4ae;">Enter a password</div>
          </div>

          <!-- Confirm Password -->
          <div class="mb-3">
            <label for="confirmPassword" class="form-label">Confirm Password</label>
            <div class="input-icon-wrap">
              <i class="fas fa-lock field-icon"></i>
              <input type="password" id="confirmPassword" name="confirmPassword" class="form-control"
                     placeholder="Repeat password" required
                     oninput="checkConfirmMatch()"
                     autocomplete="new-password"/>
              <button type="button" class="eye-toggle" onclick="togglePwd('confirmPassword','eyeConf')"
                      id="eyeConfBtn" aria-label="Toggle password">
                <i class="fas fa-eye" id="eyeConf"></i>
              </button>
              <span class="match-icon" id="matchIcon"></span>
            </div>
          </div>

          <!-- DOB + Gender -->
          <div class="row g-2 mb-3">
            <div class="col-7">
              <label for="dob" class="form-label">Date of Birth</label>
              <input type="date" id="dob" name="dateOfBirth" class="form-control"/>
            </div>
            <div class="col-5">
              <label class="form-label">Gender</label>
              <div class="d-flex gap-3 pt-1">
                <div class="form-check">
                  <input class="form-check-input" type="radio" name="gender" id="gMale" value="MALE"/>
                  <label class="form-check-label" for="gMale" style="font-size:0.85rem;">Male</label>
                </div>
                <div class="form-check">
                  <input class="form-check-input" type="radio" name="gender" id="gFemale" value="FEMALE"/>
                  <label class="form-check-label" for="gFemale" style="font-size:0.85rem;">Female</label>
                </div>
                <div class="form-check">
                  <input class="form-check-input" type="radio" name="gender" id="gOther" value="OTHER"/>
                  <label class="form-check-label" for="gOther" style="font-size:0.85rem;">Other</label>
                </div>
              </div>
            </div>
          </div>

          <!-- T&C -->
          <div class="form-check mb-4">
            <input class="form-check-input" type="checkbox" id="termsCheck" name="termsAccepted" required/>
            <label class="form-check-label" for="termsCheck" style="font-size:0.85rem;">
              I agree to the
              <a href="<c:url value='/terms'/>" target="_blank" style="color:#1565c0;font-weight:600;">Terms &amp; Conditions</a>
              and
              <a href="<c:url value='/privacy'/>" target="_blank" style="color:#1565c0;font-weight:600;">Privacy Policy</a>
            </label>
          </div>

          <button type="submit" class="btn-register" id="registerBtn">
            <i class="fas fa-user-plus me-2"></i>Create Account
          </button>
        </form>

        <p class="login-link-row">
          Already have an account?
          <a href="<c:url value='/login'/>"><i class="fas fa-right-to-bracket me-1"></i>Sign In</a>
        </p>
      </div>
    </div>

    <!-- ══ RIGHT PANEL – IMAGE ══ -->
    <div class="col-md-5 auth-right-panel d-none d-md-flex">
      <div class="text-center">
        <div class="rp-emoji">📱</div>
        <h2 class="rp-title">Why ElectroStore?</h2>
        <p class="rp-sub">Everything you love about electronics, all in one place</p>
        <div class="rp-feature">
          <div class="rp-feature-icon"><i class="fas fa-tags"></i></div>
          <div><strong>Best Prices</strong> guaranteed with price match</div>
        </div>
        <div class="rp-feature">
          <div class="rp-feature-icon"><i class="fas fa-star"></i></div>
          <div><strong>Genuine Products</strong> 100% authentic, warranty included</div>
        </div>
        <div class="rp-feature">
          <div class="rp-feature-icon"><i class="fas fa-gift"></i></div>
          <div><strong>Exclusive Deals</strong> members-only offers &amp; early access</div>
        </div>
        <div class="rp-feature">
          <div class="rp-feature-icon"><i class="fas fa-user-shield"></i></div>
          <div><strong>Safe Shopping</strong> buyer protection on every order</div>
        </div>
      </div>
    </div>

  </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="${ctx}/resources/js/main.js"></script>
<script>
  function togglePwd(inputId, iconId) {
    const inp  = document.getElementById(inputId);
    const icon = document.getElementById(iconId);
    inp.type = inp.type === 'password' ? 'text' : 'password';
    icon.className = inp.type === 'text' ? 'fas fa-eye-slash' : 'fas fa-eye';
  }

  function checkPasswordStrength(val) {
    const bar   = document.getElementById('strengthBar');
    const label = document.getElementById('strengthLabel');
    let score = 0;
    if (val.length >= 8) score++;
    if (/[A-Z]/.test(val)) score++;
    if (/[0-9]/.test(val)) score++;
    if (/[^A-Za-z0-9]/.test(val)) score++;
    const levels = [
      { pct: '0%',   color: '#e0e7ef', text: 'Enter a password',  cls: '#90a4ae' },
      { pct: '25%',  color: '#ef5350', text: 'Weak',              cls: '#ef5350' },
      { pct: '50%',  color: '#ffa726', text: 'Fair',              cls: '#ffa726' },
      { pct: '75%',  color: '#26c6da', text: 'Good',              cls: '#26c6da' },
      { pct: '100%', color: '#66bb6a', text: 'Strong ✓',          cls: '#66bb6a' }
    ];
    const lv = val.length === 0 ? levels[0] : levels[score];
    bar.style.width = lv.pct; bar.style.background = lv.color;
    label.textContent = lv.text; label.style.color = lv.cls;
  }

  function checkConfirmMatch() {
    const p1 = document.getElementById('regPassword').value;
    const p2 = document.getElementById('confirmPassword').value;
    const ic  = document.getElementById('matchIcon');
    if (!p2) { ic.innerHTML = ''; return; }
    if (p1 === p2) {
      ic.innerHTML = '<i class="fas fa-circle-check" style="color:#66bb6a"></i>';
    } else {
      ic.innerHTML = '<i class="fas fa-circle-xmark" style="color:#ef5350"></i>';
    }
  }
</script>
</body>
</html>
