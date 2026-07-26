package com.electronicstore.web.interceptor;

import com.electronicstore.facades.CartFacade;
import com.electronicstore.facades.WishlistFacade;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.authentication.AnonymousAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;
import org.springframework.web.servlet.HandlerInterceptor;

/**
 * Spring MVC {@link HandlerInterceptor} that populates cart and wishlist count
 * attributes on every HTTP request.
 * <p>
 * The counts are set as request attributes ({@code cartCount} and
 * {@code wishlistCount}) so that the shared JSP header fragment can display
 * live totals without each individual controller needing to fetch them
 * explicitly.
 * </p>
 *
 * <p>Behaviour by authentication state:
 * <ul>
 *   <li><strong>Authenticated user</strong> – delegates to {@link CartFacade} and
 *       (optionally) {@link WishlistFacade} using the authenticated user's e-mail.
 *       Any exception during facade calls is caught and logged at DEBUG level;
 *       the attribute is set to {@code 0} in that case.</li>
 *   <li><strong>Anonymous / unauthenticated user</strong> – both attributes are
 *       set to {@code 0} immediately without any database access.</li>
 * </ul>
 * </p>
 *
 * <p>{@link WishlistFacade} is injected as {@code required = false} so that the
 * interceptor continues to work correctly in environments where the wishlist
 * module is not deployed.</p>
 */
@Component
@Slf4j
public class CartInterceptor implements HandlerInterceptor {

    /**
     * Facade providing cart operations, including the item count query.
     */
    @Autowired
    private CartFacade cartFacade;

    /**
     * Optional facade providing wishlist operations.  May be {@code null} when
     * the wishlist module is not present on the classpath.
     */
    @Autowired(required = false)
    private WishlistFacade wishlistFacade;

    // -------------------------------------------------------------------------
    // HandlerInterceptor
    // -------------------------------------------------------------------------

    /**
     * Invoked before the handler method is executed.
     * <p>
     * Reads the current {@link Authentication} from the
     * {@link SecurityContextHolder}.  If the user is authenticated (and not an
     * anonymous session), their cart and wishlist counts are fetched and stored
     * as request attributes for downstream JSP fragments.
     * </p>
     *
     * @param request  the current HTTP request
     * @param response the current HTTP response
     * @param handler  the handler (or {@code HandlerMethod}) chosen to handle
     *                 the request
     * @return {@code true} always – this interceptor never blocks request
     *         processing
     */
    @Override
    public boolean preHandle(HttpServletRequest request,
                             HttpServletResponse response,
                             Object handler) {

        Authentication auth = SecurityContextHolder.getContext().getAuthentication();

        if (auth != null
                && auth.isAuthenticated()
                && !(auth instanceof AnonymousAuthenticationToken)) {

            String email = auth.getName();

            // ---------------------------------------------------------------
            // Cart count
            // ---------------------------------------------------------------
            try {
                int cartCount = cartFacade.getCartItemCount(email);
                request.setAttribute("cartCount", cartCount);
                log.debug("CartInterceptor: cartCount={} for user '{}'", cartCount, email);
            } catch (Exception e) {
                log.debug("CartInterceptor: failed to fetch cart count for '{}': {}",
                        email, e.getMessage());
                request.setAttribute("cartCount", 0);
            }

            // ---------------------------------------------------------------
            // Wishlist count (optional module)
            // ---------------------------------------------------------------
            if (wishlistFacade != null) {
                try {
                    int wishlistCount = (int) wishlistFacade.getWishlistCount(email);
                    request.setAttribute("wishlistCount", wishlistCount);
                    log.debug("CartInterceptor: wishlistCount={} for user '{}'",
                            wishlistCount, email);
                } catch (Exception e) {
                    log.debug("CartInterceptor: failed to fetch wishlist count for '{}': {}",
                            email, e.getMessage());
                    request.setAttribute("wishlistCount", 0);
                }
            } else {
                request.setAttribute("wishlistCount", 0);
            }

        } else {
            // Guest / anonymous session – zero out both counters
            request.setAttribute("cartCount", 0);
            request.setAttribute("wishlistCount", 0);
            log.debug("CartInterceptor: anonymous request – cartCount and wishlistCount set to 0");
        }

        return true;
    }
}
