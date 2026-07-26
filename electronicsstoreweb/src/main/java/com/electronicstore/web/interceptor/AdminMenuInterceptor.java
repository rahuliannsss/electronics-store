package com.electronicstore.web.interceptor;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;
import org.springframework.web.servlet.HandlerInterceptor;
import org.springframework.web.servlet.ModelAndView;

/**
 * Spring MVC {@link HandlerInterceptor} that adds the {@code activeAdminMenu}
 * attribute to the model for every admin page.
 * <p>
 * The attribute is consumed by the shared admin sidebar JSP fragment to
 * highlight the currently active navigation item.  The interceptor is
 * registered only for {@code /admin/**} paths (see
 * {@code com.electronicstore.web.config.WebMvcConfig#addInterceptors}), so
 * it has no effect on public or customer-facing URLs.
 * </p>
 *
 * <p>Resolved values of {@code activeAdminMenu}:
 * <table border="1" cellpadding="4">
 *   <tr><th>URL segment</th><th>Resolved value</th></tr>
 *   <tr><td>/admin/products/**</td><td>products</td></tr>
 *   <tr><td>/admin/orders/**</td><td>orders</td></tr>
 *   <tr><td>/admin/users/**</td><td>users</td></tr>
 *   <tr><td>/admin/categories/**</td><td>categories</td></tr>
 *   <tr><td>/admin (or any other /admin/** path)</td><td>dashboard</td></tr>
 * </table>
 * </p>
 */
@Component
@Slf4j
public class AdminMenuInterceptor implements HandlerInterceptor {

    // -------------------------------------------------------------------------
    // HandlerInterceptor
    // -------------------------------------------------------------------------

    /**
     * Invoked after the handler has executed and the {@link ModelAndView} has been
     * populated, but before the view is rendered.
     * <p>
     * Inspects the request URI and sets {@code activeAdminMenu} in the model so
     * that the admin sidebar template can apply the correct CSS active class.
     * The method is a no-op when:
     * <ul>
     *   <li>{@code modelAndView} is {@code null} (e.g. REST endpoints returning
     *       {@code @ResponseBody}).</li>
     *   <li>The request URI does not start with {@code /admin}.</li>
     * </ul>
     * </p>
     *
     * @param request      the current HTTP request
     * @param response     the current HTTP response
     * @param handler      the handler (or {@code HandlerMethod}) that was invoked
     * @param modelAndView the {@link ModelAndView} returned by the handler, or
     *                     {@code null} if the handler wrote directly to the response
     */
    @Override
    public void postHandle(HttpServletRequest request,
                           HttpServletResponse response,
                           Object handler,
                           ModelAndView modelAndView) {

        String uri = request.getRequestURI();

        // Skip non-admin requests and requests without a model (e.g. @ResponseBody)
        if (modelAndView == null || !uri.startsWith("/admin")) {
            return;
        }

        String activeMenu = resolveActiveMenu(uri);
        modelAndView.getModel().put("activeAdminMenu", activeMenu);

        log.debug("AdminMenuInterceptor: uri='{}' → activeAdminMenu='{}'", uri, activeMenu);
    }

    // -------------------------------------------------------------------------
    // Helpers
    // -------------------------------------------------------------------------

    /**
     * Determines the active admin menu key from the given request URI.
     * <p>
     * The matching is intentionally simple (substring containment) so that deep
     * sub-paths (e.g. {@code /admin/products/123/edit}) are correctly attributed
     * to their parent section.
     * </p>
     *
     * @param uri the full request URI (context-path relative)
     * @return one of {@code "products"}, {@code "orders"}, {@code "users"},
     *         {@code "categories"}, or {@code "dashboard"} (default)
     */
    private String resolveActiveMenu(String uri) {
        if (uri.contains("/admin/products")) {
            return "products";
        } else if (uri.contains("/admin/orders")) {
            return "orders";
        } else if (uri.contains("/admin/users")) {
            return "users";
        } else if (uri.contains("/admin/categories")) {
            return "categories";
        }
        return "dashboard";
    }
}
