<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<!-- =========================================================
     SITE FOOTER
     ========================================================= -->
<footer class="site-footer mt-5">
    <div class="container">
        <div class="footer-grid">
            <!-- Brand -->
            <div class="footer-brand">
                <a href="${pageContext.request.contextPath}/" class="site-logo text-decoration-none">
                    <i class="fas fa-bolt"></i> ElectronicsHub
                </a>
                <p class="footer-desc">Your trusted destination for premium electronics. Shop the latest tech at unbeatable prices with fast delivery.</p>
                <div class="footer-social">
                    <a href="#" class="social-icon" title="Facebook"><i class="fab fa-facebook-f"></i></a>
                    <a href="#" class="social-icon" title="Instagram"><i class="fab fa-instagram"></i></a>
                    <a href="#" class="social-icon" title="Twitter"><i class="fab fa-twitter"></i></a>
                    <a href="#" class="social-icon" title="YouTube"><i class="fab fa-youtube"></i></a>
                </div>
                <!-- Trust Badges -->
                <div class="mt-3 d-flex gap-2 flex-wrap">
                    <span style="background:rgba(255,255,255,.08);color:#94A3B8;padding:4px 10px;border-radius:6px;font-size:.75rem;"><i class="fas fa-shield-alt me-1"></i>Secure Payment</span>
                    <span style="background:rgba(255,255,255,.08);color:#94A3B8;padding:4px 10px;border-radius:6px;font-size:.75rem;"><i class="fas fa-undo me-1"></i>Easy Returns</span>
                </div>
            </div>

            <!-- Quick Links -->
            <div class="footer-col">
                <h4>Quick Links</h4>
                <ul class="footer-links">
                    <li><a href="${pageContext.request.contextPath}/">Home</a></li>
                    <li><a href="${pageContext.request.contextPath}/products">All Products</a></li>
                    <li><a href="${pageContext.request.contextPath}/products/sale">Sale &amp; Offers</a></li>
                    <li><a href="${pageContext.request.contextPath}/search">Search</a></li>
                    <li><a href="${pageContext.request.contextPath}/cart">Cart</a></li>
                    <li><a href="${pageContext.request.contextPath}/wishlist">Wishlist</a></li>
                </ul>
            </div>

            <!-- Categories -->
            <div class="footer-col">
                <h4>Categories</h4>
                <ul class="footer-links">
                    <li><a href="${pageContext.request.contextPath}/products/category/laptops"><i class="fas fa-laptop me-1"></i> Laptops</a></li>
                    <li><a href="${pageContext.request.contextPath}/products/category/smartphones"><i class="fas fa-mobile-alt me-1"></i> Smartphones</a></li>
                    <li><a href="${pageContext.request.contextPath}/products/category/televisions"><i class="fas fa-tv me-1"></i> Televisions</a></li>
                    <li><a href="${pageContext.request.contextPath}/products/category/tablets"><i class="fas fa-tablet-alt me-1"></i> Tablets</a></li>
                    <li><a href="${pageContext.request.contextPath}/products/category/cameras"><i class="fas fa-camera me-1"></i> Cameras</a></li>
                    <li><a href="${pageContext.request.contextPath}/products/category/audio"><i class="fas fa-headphones me-1"></i> Audio</a></li>
                </ul>
            </div>

            <!-- Support -->
            <div class="footer-col">
                <h4>Customer Support</h4>
                <ul class="footer-links">
                    <li><a href="#">Help Center</a></li>
                    <li><a href="#">Track Your Order</a></li>
                    <li><a href="#">Return Policy</a></li>
                    <li><a href="#">Warranty Info</a></li>
                    <li><a href="#">Privacy Policy</a></li>
                    <li><a href="#">Terms of Service</a></li>
                </ul>
                <div class="mt-3">
                    <p style="color:#F8FAFC;font-size:.875rem;font-weight:600;">Contact Us</p>
                    <p style="color:#64748B;font-size:.8rem;"><i class="fas fa-phone me-1"></i> +91-9876543210</p>
                    <p style="color:#64748B;font-size:.8rem;"><i class="fas fa-envelope me-1"></i> support@electronicshub.com</p>
                    <p style="color:#64748B;font-size:.8rem;"><i class="fas fa-clock me-1"></i> Mon–Sat, 9AM–6PM</p>
                </div>
            </div>
        </div>
    </div>

    <!-- Footer Bottom Bar -->
    <div class="footer-bottom">
        <div class="container">
            <div class="d-flex justify-content-between align-items-center flex-wrap gap-2">
                <p style="color:#475569;font-size:.8rem;">© 2024 ElectronicsHub. All rights reserved. | Built with Spring MVC &amp; SAP Hybris Architecture</p>
                <div class="payment-icons" style="color:#475569;">
                    <i class="fab fa-cc-visa" title="Visa"></i>
                    <i class="fab fa-cc-mastercard" title="Mastercard"></i>
                    <i class="fab fa-cc-paypal" title="PayPal"></i>
                    <i class="fab fa-google-pay" title="Google Pay"></i>
                    <i class="fas fa-university" title="Net Banking"></i>
                </div>
            </div>
        </div>
    </div>
</footer>

<!-- =========================================================
     SCRIPTS
     ========================================================= -->
<!-- Bootstrap JS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>

<!-- Chart.js (loaded only on admin pages) -->
<c:if test="${currentSection == 'admin'}">
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>
    <script src="${pageContext.request.contextPath}/resources/js/admin.js"></script>
</c:if>

<!-- Main Application Script -->
<script src="${pageContext.request.contextPath}/resources/js/main.js"></script>

<!-- Page-specific Script -->
<c:if test="${not empty extraJs}">
    <script src="${pageContext.request.contextPath}/resources/js/${extraJs}"></script>
</c:if>

<!-- Mega Menu hover logic (inline, tiny) -->
<script>
(function() {
  const wrapper = document.querySelector('.mega-menu-wrapper');
  const menu = document.getElementById('megaMenu');
  if (wrapper && menu) {
    wrapper.addEventListener('mouseenter', () => menu.classList.add('show'));
    wrapper.addEventListener('mouseleave', () => menu.classList.remove('show'));
  }
  // Mobile menu
  window.openMobileMenu = function() {
    document.getElementById('mobileDrawer').style.transform = 'translateX(0)';
    document.getElementById('mobileOverlay').style.display = 'block';
    document.body.style.overflow = 'hidden';
  };
  window.closeMobileMenu = function() {
    document.getElementById('mobileDrawer').style.transform = 'translateX(-100%)';
    document.getElementById('mobileOverlay').style.display = 'none';
    document.body.style.overflow = '';
  };
  document.getElementById('mobileMenuToggle')?.addEventListener('click', openMobileMenu);
})();
</script>

<!-- Inline page script -->
<c:if test="${not empty inlineScript}">
    <script>${inlineScript}</script>
</c:if>

</body>
</html>
