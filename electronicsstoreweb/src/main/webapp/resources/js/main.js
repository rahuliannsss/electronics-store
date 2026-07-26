/**
 * ElectronicsHub — Main JavaScript
 * Handles: Cart AJAX, Wishlist AJAX, Toast notifications, Hero slider, Scroll animations
 */
'use strict';

/* ── CSRF Token (read from meta tags set in header.jsp) ──── */
const CSRF_TOKEN = document.querySelector('meta[name="_csrf"]')?.content || '';
const CSRF_HEADER = document.querySelector('meta[name="_csrf_header"]')?.content || 'X-CSRF-TOKEN';
const CTX = document.querySelector('meta[name="ctx"]')?.content || '';

/* ============================================================
   TOAST NOTIFICATION SYSTEM
   ============================================================ */
function showToast(message, type = 'success') {
    let container = document.querySelector('.toast-container');
    if (!container) {
        container = document.createElement('div');
        container.className = 'toast-container';
        document.body.appendChild(container);
    }
    const toast = document.createElement('div');
    const icons = { success: '✓', error: '✕', info: 'ℹ', warning: '⚠' };
    toast.className = `toast-msg ${type}`;
    toast.innerHTML = `<span style="margin-right:8px;">${icons[type] || '•'}</span>${message}`;
    container.appendChild(toast);
    setTimeout(() => {
        toast.style.animation = 'slideOut .3s ease forwards';
        setTimeout(() => toast.remove(), 300);
    }, 3000);
}

/* ============================================================
   CART OPERATIONS
   ============================================================ */
function addToCart(productId, quantity = 1) {
    fetch(CTX + '/cart/add', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
            [CSRF_HEADER]: CSRF_TOKEN
        },
        body: `productId=${productId}&quantity=${quantity}`
    })
    .then(r => r.json())
    .then(data => {
        if (data.success) {
            showToast('Added to cart!', 'success');
            updateCartCount(data.cartCount);
        } else {
            showToast(data.message || 'Failed to add to cart', 'error');
        }
    })
    .catch(() => showToast('Network error. Please try again.', 'error'));
}

function updateCartCount(count) {
    document.querySelectorAll('.cart-badge').forEach(el => {
        el.textContent = count;
        el.style.display = count > 0 ? 'flex' : 'none';
        el.animate([{ transform: 'scale(0)' }, { transform: 'scale(1.3)' }, { transform: 'scale(1)' }],
            { duration: 300 });
    });
}

/* ============================================================
   WISHLIST OPERATIONS
   ============================================================ */
function addToWishlist(productId) {
    if (!document.querySelector('meta[name="user"]')?.content) {
        window.location.href = CTX + '/auth/login?redirect=' + encodeURIComponent(window.location.pathname);
        return;
    }
    const btn = document.getElementById('wishBtn-' + productId) || document.getElementById('detailWishBtn');
    const isWishlisted = btn?.classList.contains('wishlisted');
    const endpoint = isWishlisted ? '/wishlist/remove' : '/wishlist/add';

    fetch(CTX + endpoint, {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded', [CSRF_HEADER]: CSRF_TOKEN },
        body: `productId=${productId}`
    })
    .then(r => r.json())
    .then(data => {
        if (data.success) {
            if (btn) {
                btn.classList.toggle('wishlisted');
                const icon = btn.querySelector('i');
                if (icon) icon.className = btn.classList.contains('wishlisted') ? 'fas fa-heart' : 'far fa-heart';
            }
            updateWishlistCount(data.wishlistCount);
            showToast(data.message, 'success');
        } else {
            showToast(data.message || 'Error updating wishlist', 'error');
        }
    })
    .catch(() => showToast('Network error. Please try again.', 'error'));
}

function updateWishlistCount(count) {
    document.querySelectorAll('.wishlist-badge').forEach(el => {
        el.textContent = count;
        el.style.display = count > 0 ? 'flex' : 'none';
    });
}

/* ============================================================
   HERO SLIDER
   ============================================================ */
(function initSlider() {
    const slides  = document.querySelectorAll('.hero-slide');
    const dots    = document.querySelectorAll('.dot');
    if (!slides.length) return;

    let current = 0, timer = null;

    function goTo(index) {
        slides[current].style.display = 'none';
        dots[current]?.classList.remove('active');
        current = (index + slides.length) % slides.length;
        slides[current].style.display = 'flex';
        dots[current]?.classList.add('active');
        slides[current].style.opacity = '0';
        slides[current].animate([{ opacity: 0 }, { opacity: 1 }], { duration: 500 }).onfinish = () => {
            slides[current].style.opacity = '1';
        };
    }

    function next() { goTo(current + 1); }
    function prev() { goTo(current - 1); }

    function startAuto() { timer = setInterval(next, 5000); }
    function stopAuto()  { clearInterval(timer); }

    // Init
    slides.forEach((s, i) => { s.style.display = i === 0 ? 'flex' : 'none'; });
    dots[0]?.classList.add('active');
    startAuto();

    document.querySelector('.slider-next')?.addEventListener('click', () => { stopAuto(); next(); startAuto(); });
    document.querySelector('.slider-prev')?.addEventListener('click', () => { stopAuto(); prev(); startAuto(); });
    dots.forEach((dot, i) => { dot.addEventListener('click', () => { stopAuto(); goTo(i); startAuto(); }); });

    // Pause on hover
    document.querySelector('.hero-slider')?.addEventListener('mouseenter', stopAuto);
    document.querySelector('.hero-slider')?.addEventListener('mouseleave', startAuto);
})();

/* ============================================================
   SEARCH AUTOCOMPLETE
   ============================================================ */
(function initSearch() {
    const inp   = document.getElementById('searchInput');
    const box   = document.getElementById('searchSuggestions');
    if (!inp || !box) return;
    let debounce = null;

    inp.addEventListener('input', () => {
        clearTimeout(debounce);
        const q = inp.value.trim();
        if (q.length < 2) { box.innerHTML = ''; box.style.display = 'none'; return; }
        debounce = setTimeout(() => {
            fetch(CTX + '/search/suggestions?q=' + encodeURIComponent(q))
                .then(r => r.json())
                .then(list => {
                    if (!list.length) { box.style.display = 'none'; return; }
                    box.innerHTML = list.map(s => `<div class="suggestion-item" onclick="doSearch('${s}')">${s}</div>`).join('');
                    box.style.display = 'block';
                });
        }, 220);
    });

    document.addEventListener('click', e => { if (!inp.contains(e.target)) { box.style.display = 'none'; } });
})();

function doSearch(term) {
    const inp = document.getElementById('searchInput');
    if (inp) { inp.value = term; inp.closest('form').submit(); }
}

/* ============================================================
   DARK MODE TOGGLE
   ============================================================ */
const savedTheme = localStorage.getItem('theme') || 'light';
document.documentElement.setAttribute('data-theme', savedTheme);

function toggleDarkMode() {
    const theme = document.documentElement.getAttribute('data-theme') === 'dark' ? 'light' : 'dark';
    document.documentElement.setAttribute('data-theme', theme);
    localStorage.setItem('theme', theme);
    const icon = document.getElementById('themeIcon');
    if (icon) icon.className = theme === 'dark' ? 'fas fa-sun' : 'fas fa-moon';
}

/* ============================================================
   SCROLL ANIMATION (IntersectionObserver)
   ============================================================ */
const observer = new IntersectionObserver(entries => {
    entries.forEach(e => { if (e.isIntersecting) { e.target.classList.add('in-view'); observer.unobserve(e.target); } });
}, { threshold: 0.1 });

document.querySelectorAll('.animate-on-scroll').forEach(el => observer.observe(el));

/* ============================================================
   SMOOTH SCROLL TO TOP
   ============================================================ */
const scrollTopBtn = document.querySelector('.scroll-top-btn');
if (scrollTopBtn) {
    window.addEventListener('scroll', () => {
        scrollTopBtn.classList.toggle('show', window.scrollY > 400);
    });
    scrollTopBtn.addEventListener('click', () => window.scrollTo({ top: 0, behavior: 'smooth' }));
}

/* ============================================================
   MOBILE MENU TOGGLE
   ============================================================ */
document.getElementById('mobileMenuBtn')?.addEventListener('click', () => {
    document.getElementById('mobileNav')?.classList.toggle('show');
});

/* ============================================================
   BACK TO HOME ON LOGO
   ============================================================ */
document.querySelectorAll('.site-logo').forEach(el => {
    el.style.cursor = 'pointer';
});

/* ============================================================
   INIT: Update counts on page load
   ============================================================ */
window.addEventListener('DOMContentLoaded', () => {
    // Update theme icon
    const icon = document.getElementById('themeIcon');
    if (icon) icon.className = savedTheme === 'dark' ? 'fas fa-sun' : 'fas fa-moon';

    // Fetch current cart count
    fetch(CTX + '/cart/count')
        .then(r => r.json())
        .then(count => updateCartCount(count))
        .catch(() => {});

    // Animate elements already in view
    document.querySelectorAll('.animate-on-scroll').forEach(el => {
        const rect = el.getBoundingClientRect();
        if (rect.top < window.innerHeight) el.classList.add('in-view');
        else observer.observe(el);
    });
});
