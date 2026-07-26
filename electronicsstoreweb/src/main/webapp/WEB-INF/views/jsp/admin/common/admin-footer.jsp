    </div><!-- /padding -->
</div><!-- /admin-content -->

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/resources/js/main.js"></script>
<script>
// Responsive sidebar toggle
const sidebar = document.getElementById('adminSidebar');
document.addEventListener('click', function(e) {
    if (sidebar && !sidebar.contains(e.target) && e.target.id !== 'sidebarToggle') {
        sidebar.classList.remove('open');
    }
});
</script>
</body>
</html>
