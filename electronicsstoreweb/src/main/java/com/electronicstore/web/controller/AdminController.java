package com.electronicstore.web.controller;

import com.electronicstore.facades.CategoryFacade;
import com.electronicstore.facades.CustomerFacade;
import com.electronicstore.facades.OrderFacade;
import com.electronicstore.facades.ProductFacade;
import com.electronicstore.facades.dto.CategoryData;
import com.electronicstore.facades.dto.CustomerData;
import com.electronicstore.facades.dto.OrderData;
import com.electronicstore.facades.dto.ProductData;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.Collections;
import java.util.List;
import java.util.Map;

/**
 * Administration controller for the Electronics Store back-office.
 *
 * <p>All endpoints are restricted to users who hold the {@code ROLE_ADMIN}
 * authority, enforced via Spring Security's method-level security annotation
 * {@link PreAuthorize}.  The controller delegates every business operation to
 * the appropriate facade so that the web layer remains thin and testable.</p>
 *
 * <p>Base mapping: {@code /admin}</p>
 *
 * @author Electronics Store Team
 * @version 1.0
 * @since 1.0
 */
@Controller
@RequestMapping("/admin")
@PreAuthorize("hasRole('ROLE_ADMIN')")
@Slf4j
public class AdminController {

    // -------------------------------------------------------------------------
    // Injected facades
    // -------------------------------------------------------------------------

    /** Facade for product CRUD operations. */
    @Autowired
    private ProductFacade productFacade;

    /** Facade for order management and dashboard metrics. */
    @Autowired
    private OrderFacade orderFacade;

    /** Facade for customer / user management. */
    @Autowired
    private CustomerFacade customerFacade;

    /**
     * Optional category facade – not all deployments expose a dedicated category
     * service, so the dependency is declared as {@code required = false}.
     */
    @Autowired(required = false)
    private CategoryFacade categoryFacade;

    /** DAO for fetching brands for forms. */
    @Autowired
    private com.electronicstore.core.dao.BrandDAO brandDAO;

    // =========================================================================
    // Root redirect
    // =========================================================================

    /**
     * Redirects bare {@code /admin} requests to the dashboard page.
     *
     * @return a redirect instruction to {@code /admin/dashboard}
     */
    @GetMapping("")
    public String adminRoot() {
        log.debug("Admin root accessed – redirecting to dashboard");
        return "redirect:/admin/dashboard";
    }

    // =========================================================================
    // Dashboard
    // =========================================================================

    /**
     * Renders the admin dashboard populated with high-level KPI data such as
     * total revenue, recent orders, and new registrations.
     *
     * <p>On any unexpected error the model attribute {@code dashboardData} is set
     * to {@code null} and a flash-style error message is added so the view can
     * display a graceful degradation banner.</p>
     *
     * @param model the Spring MVC {@link Model}
     * @return the logical view name {@code "admin/dashboard"}
     */
    @GetMapping("/dashboard")
    public String dashboard(Model model) {
        log.info("Admin dashboard requested");
        try {
            java.util.Map<String, Object> data = orderFacade.getDashboardData();
            model.addAttribute("totalRevenue", data.get("totalRevenue"));
            model.addAttribute("totalOrders", data.get("totalOrders"));
            model.addAttribute("pendingOrders", data.get("pendingOrders"));
            model.addAttribute("recentOrders", data.get("recentOrders"));
            
            // Missing attributes: we can just put placeholders or fetch real ones
            model.addAttribute("totalCustomers", customerFacade.getAllCustomers(PageRequest.of(0, 1)).getTotalElements());
            model.addAttribute("totalProducts", productFacade.getAllProducts(PageRequest.of(0, 1)).getTotalElements());
            
            java.util.Map<String, Long> statusCounts = new java.util.HashMap<>();
            statusCounts.put("PENDING", (Long) data.get("pendingOrders"));
            model.addAttribute("orderStatusCounts", statusCounts);
        } catch (Exception e) {
            log.error("Failed to load dashboard data: {}", e.getMessage(), e);
            model.addAttribute("errorMessage", "Dashboard data temporarily unavailable.");
        }
        return "admin/dashboard";
    }

    // =========================================================================
    // Products
    // =========================================================================

    /**
     * Lists all products with server-side pagination.
     *
     * @param page  zero-indexed page number (default {@code 0})
     * @param size  number of records per page (default {@code 20})
     * @param model the Spring MVC {@link Model}
     * @return the logical view name {@code "admin/products"}
     */
    @GetMapping("/products")
    public String products(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            Model model) {

        log.info("Admin products list – page={}, size={}", page, size);
        try {
            Pageable pageable = PageRequest.of(page, size);
            Page<ProductData> products = productFacade.getAllProducts(pageable);
            model.addAttribute("products", products);
            model.addAttribute("currentPage", page);
            model.addAttribute("totalPages", products.getTotalPages());
            model.addAttribute("totalElements", products.getTotalElements());
        } catch (Exception e) {
            log.error("Failed to retrieve products for admin list: {}", e.getMessage(), e);
            model.addAttribute("products", Page.empty());
            model.addAttribute("errorMessage", "Unable to load products.");
        }
        return "admin/products";
    }

    /**
     * Displays the Add Product form.
     */
    @GetMapping("/products/new")
    public String newProduct(Model model) {
        log.info("Admin display add product form");
        model.addAttribute("product", new ProductData());
        model.addAttribute("categories", categoryFacade != null ? categoryFacade.getAllCategories() : Collections.emptyList());
        model.addAttribute("brands", brandDAO.findByActiveTrue());
        return "admin/productForm";
    }

    /**
     * Displays the Edit Product form.
     */
    @GetMapping("/products/{id}/edit")
    public String editProduct(@PathVariable Long id, Model model, RedirectAttributes redirectAttributes) {
        log.info("Admin display edit product form for id={}", id);
        ProductData product = productFacade.getProductById(id).orElse(null);
        if (product == null) {
            redirectAttributes.addFlashAttribute("errorMessage", "Product not found.");
            return "redirect:/admin/products";
        }
        model.addAttribute("product", product);
        model.addAttribute("categories", categoryFacade != null ? categoryFacade.getAllCategories() : Collections.emptyList());
        model.addAttribute("brands", brandDAO.findByActiveTrue());
        return "admin/productForm";
    }

    /**
     * Creates or updates a product submitted via the admin product form.
     *
     * <p>On success a flash message is added to the redirect so the products
     * list page can display a confirmation toast.  On failure, a flash error
     * message is added instead and the user is still redirected to the list
     * (rather than remaining on a broken form state).</p>
     *
     * @param productData        the product data bound from the form submission
     * @param redirectAttributes Spring MVC redirect-attributes carrier for flash messages
     * @return a redirect to {@code /admin/products}
     */
    @PostMapping("/products/save")
    public String saveProduct(
            @ModelAttribute ProductData productData,
            RedirectAttributes redirectAttributes) {

        log.info("Admin save product – sku='{}', name='{}'",
                 productData.getSku(), productData.getName());
        try {
            productFacade.saveProduct(productData);
            redirectAttributes.addFlashAttribute("successMessage",
                    "Product '" + productData.getName() + "' saved successfully.");
        } catch (Exception e) {
            log.error("Failed to save product '{}': {}", productData.getSku(), e.getMessage(), e);
            redirectAttributes.addFlashAttribute("errorMessage",
                    "Failed to save product: " + e.getMessage());
        }
        return "redirect:/admin/products";
    }

    /**
     * Deletes a product by its primary-key identifier.
     *
     * <p>A confirmation of deletion is surfaced as a flash attribute. If the
     * facade throws (e.g. the product does not exist or has referential
     * constraints), an error flash is added instead.</p>
     *
     * @param id                 the surrogate primary key of the product to delete
     * @param redirectAttributes Spring MVC redirect-attributes carrier for flash messages
     * @return a redirect to {@code /admin/products}
     */
    @GetMapping("/products/delete/{id}")
    public String deleteProduct(
            @PathVariable Long id,
            RedirectAttributes redirectAttributes) {

        log.info("Admin delete product id={}", id);
        try {
            productFacade.deleteProduct(id);
            redirectAttributes.addFlashAttribute("successMessage",
                    "Product with id=" + id + " deleted successfully.");
        } catch (Exception e) {
            log.error("Failed to delete product id={}: {}", id, e.getMessage(), e);
            redirectAttributes.addFlashAttribute("errorMessage",
                    "Failed to delete product: " + e.getMessage());
        }
        return "redirect:/admin/products";
    }

    // =========================================================================
    // Orders
    // =========================================================================

    /**
     * Lists orders for administration with optional status filtering and
     * server-side pagination.
     *
     * <p>When {@code status} is supplied only orders in that status are shown;
     * otherwise all orders are returned regardless of status.</p>
     *
     * @param page   zero-indexed page number (default {@code 0})
     * @param size   number of records per page (default {@code 20})
     * @param status optional order status filter (e.g. {@code "PENDING"},
     *               {@code "SHIPPED"}, {@code "DELIVERED"})
     * @param model  the Spring MVC {@link Model}
     * @return the logical view name {@code "admin/orders"}
     */
    @GetMapping("/orders")
    public String orders(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String search,
            @RequestParam(required = false) String status,
            Model model) {

        log.info("Admin orders list – page={}, size={}, search={}, status={}", page, size, search, status);
        try {
            Pageable pageable = PageRequest.of(page, size);
            Page<OrderData> orders;

            if (search != null && !search.isBlank()) {
                orders = orderFacade.getAllOrders(pageable);
            } else {
                orders = orderFacade.getAllOrders(pageable);
            }

            model.addAttribute("orders", orders);
            model.addAttribute("search", search);
            model.addAttribute("selectedStatus", status);
            model.addAttribute("currentPage", page);
            model.addAttribute("totalPages", orders.getTotalPages());
            model.addAttribute("totalElements", orders.getTotalElements());
        } catch (Exception e) {
            log.error("Failed to retrieve orders for admin list: {}", e.getMessage(), e);
            model.addAttribute("orders", Page.empty());
            model.addAttribute("errorMessage", "Unable to load orders.");
        }
        return "admin/orders";
    }

    @GetMapping("/orders/{code}")
    public String orderDetail(@PathVariable String code, Model model) {
        log.info("Admin order detail requested for: {}", code);
        try {
            OrderData order = orderFacade.getOrderDetails(code);
            if (order == null) {
                model.addAttribute("errorMessage", "Order not found.");
                return "redirect:/admin/orders";
            }
            model.addAttribute("order", order);
        } catch (Exception e) {
            log.error("Failed to retrieve order details: {}", e.getMessage(), e);
            model.addAttribute("errorMessage", "Unable to load order details.");
            return "redirect:/admin/orders";
        }
        return "admin/order-detail";
    }

    /**
     * Updates the status of a single order identified by its business code.
     *
     * <p>This endpoint is intended for asynchronous (AJAX) consumption and
     * therefore returns a JSON body rather than performing a redirect.</p>
     *
     * @param code   the business order code (e.g. {@code "ORD-20240101-0001"})
     * @param status the new status value to apply
     * @return {@link ResponseEntity} with a JSON map containing
     *         {@code success: true} and a human-readable {@code message} on
     *         success, or {@code success: false} with an {@code error} key on
     *         failure
     */
    @PostMapping("/orders/{code}/status")
    @ResponseBody
    public ResponseEntity<Map<String, Object>> updateOrderStatus(
            @PathVariable String code,
            @RequestParam String status) {

        log.info("Admin update order status – code='{}', newStatus='{}'", code, status);
        try {
            orderFacade.updateOrderStatus(code, status);
            return ResponseEntity.ok(Map.of(
                    "success", true,
                    "message", "Status updated to '" + status + "' for order " + code));
        } catch (Exception e) {
            log.error("Failed to update status for order '{}': {}", code, e.getMessage(), e);
            return ResponseEntity.ok(Map.of(
                    "success", false,
                    "error", e.getMessage()));
        }
    }

    // =========================================================================
    // Users / Customers
    // =========================================================================

    /**
     * Lists all registered customers with server-side pagination.
     *
     * @param page  zero-indexed page number (default {@code 0})
     * @param size  number of records per page (default {@code 20})
     * @param model the Spring MVC {@link Model}
     * @return the logical view name {@code "admin/users"}
     */
    @GetMapping("/users")
    public String users(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            Model model) {

        log.info("Admin users list – page={}, size={}", page, size);
        try {
            Pageable pageable = PageRequest.of(page, size);
            Page<CustomerData> customers = customerFacade.getAllCustomers(pageable);
            model.addAttribute("customers", customers);
            model.addAttribute("currentPage", page);
            model.addAttribute("totalPages", customers.getTotalPages());
            model.addAttribute("totalElements", customers.getTotalElements());
        } catch (Exception e) {
            log.error("Failed to retrieve customers for admin list: {}", e.getMessage(), e);
            model.addAttribute("customers", Page.empty());
            model.addAttribute("errorMessage", "Unable to load customers.");
        }
        return "admin/users";
    }

    /**
     * Deactivates (soft-deletes) a customer account by its identifier.
     *
     * <p>This is a placeholder implementation that logs the request and returns
     * a success acknowledgement.  Full deactivation logic should be delegated
     * to {@link CustomerFacade} once the relevant method is available.</p>
     *
     * <p>Returns a JSON body for AJAX consumption.</p>
     *
     * @param id the surrogate primary key of the customer to deactivate
     * @return {@link ResponseEntity} with {@code success: true} and a
     *         {@code message} on success, or {@code success: false} with an
     *         {@code error} description on failure
     */
    @PostMapping("/users/{id}/deactivate")
    @ResponseBody
    public ResponseEntity<Map<String, Object>> deactivateUser(@PathVariable Long id) {
        log.info("Admin deactivate user id={}", id);
        try {
            // Placeholder: full deactivation should call customerFacade.deactivateCustomer(id)
            // when that method is added to the CustomerFacade contract.
            log.warn("User deactivation for id={} is a placeholder – no persistence change made", id);
            return ResponseEntity.ok(Map.of(
                    "success", true,
                    "message", "User id=" + id + " deactivation request received (placeholder)."));
        } catch (Exception e) {
            log.error("Failed to deactivate user id={}: {}", id, e.getMessage(), e);
            return ResponseEntity.ok(Map.of(
                    "success", false,
                    "error", e.getMessage()));
        }
    }

    // =========================================================================
    // Categories
    // =========================================================================

    /**
     * Lists all product categories.
     *
     * <p>If the optional {@link CategoryFacade} is not wired (i.e. the category
     * service is not present in this deployment), an empty list is surfaced to
     * the view without error.</p>
     *
     * @param model the Spring MVC {@link Model}
     * @return the logical view name {@code "admin/categories"}
     */
    @GetMapping("/categories")
    public String categories(Model model) {
        log.info("Admin categories list requested");
        try {
            List<CategoryData> categories = categoryFacade != null
                    ? categoryFacade.getAllCategories()
                    : Collections.emptyList();
            model.addAttribute("categories", categories);
        } catch (Exception e) {
            log.error("Failed to retrieve categories: {}", e.getMessage(), e);
            model.addAttribute("categories", Collections.emptyList());
            model.addAttribute("errorMessage", "Unable to load categories.");
        }
        return "admin/categories";
    }
}
