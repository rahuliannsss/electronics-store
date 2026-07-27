package com.electronicstore.web.controller;

import com.electronicstore.facades.CartFacade;
import com.electronicstore.facades.CustomerFacade;
import com.electronicstore.facades.OrderFacade;
import com.electronicstore.facades.dto.AddressData;
import com.electronicstore.facades.dto.CartData;
import com.electronicstore.facades.dto.OrderData;
import com.electronicstore.web.validator.CheckoutForm;
import com.electronicstore.web.validator.CheckoutValidator;
import jakarta.servlet.http.HttpSession;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.WebDataBinder;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.InitBinder;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.math.BigDecimal;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Spring MVC Controller responsible for all checkout-related HTTP operations.
 *
 * <p>Handles displaying the checkout form, placing orders, adding addresses,
 * and retrieving order cost summaries. All endpoints on this controller require
 * the caller to hold the {@code ROLE_CUSTOMER} authority, enforced via the
 * class-level {@link PreAuthorize} annotation.</p>
 *
 * <p>Form validation is delegated to {@link CheckoutValidator}, which is
 * registered for the {@code checkoutForm} model attribute via
 * {@link #initBinder(WebDataBinder)}.</p>
 *
 * <p>Shipping cost thresholds are externalized to application properties so
 * that they can be adjusted without a code change:</p>
 * <ul>
 *   <li>{@code app.cart.free-shipping-threshold} – minimum order value for
 *       free shipping (default ₹499)</li>
 *   <li>{@code app.cart.shipping-charge} – flat shipping charge applied when
 *       the threshold is not met (default ₹49)</li>
 * </ul>
 *
 * @author Electronics Store Development Team
 * @version 1.0
 * @since 1.0
 */
@Slf4j
@Controller
@PreAuthorize("hasRole('ROLE_CUSTOMER')")
public class CheckoutController {

    // -------------------------------------------------------------------------
    // Injected dependencies
    // -------------------------------------------------------------------------

    /** Facade providing shopping-cart business operations. */
    @Autowired
    private CartFacade cartFacade;

    /** Facade providing order-management business operations. */
    @Autowired
    private OrderFacade orderFacade;

    /** Facade providing customer/profile business operations. */
    @Autowired
    private CustomerFacade customerFacade;

    /** Validator applied to the {@code checkoutForm} model attribute. */
    @Autowired
    private CheckoutValidator checkoutValidator;

    @Autowired
    private com.electronicstore.core.service.PaymentService paymentService;

    // -------------------------------------------------------------------------
    // Configurable thresholds
    // -------------------------------------------------------------------------

    /**
     * Minimum cart subtotal (inclusive) at which free shipping is offered.
     * Defaults to {@code 499} if the property is not defined.
     */
    @Value("${app.cart.free-shipping-threshold:499}")
    private BigDecimal freeShippingThreshold;

    /**
     * Flat shipping charge applied when the cart subtotal is below
     * {@link #freeShippingThreshold}. Defaults to {@code 49} if the property
     * is not defined.
     */
    @Value("${app.cart.shipping-charge:49}")
    private BigDecimal shippingCharge;

    // -------------------------------------------------------------------------
    // Data-binder initialization
    // -------------------------------------------------------------------------

    /**
     * Registers {@link CheckoutValidator} for the {@code checkoutForm} model
     * attribute so that Spring MVC automatically validates the form on submit.
     *
     * @param binder the {@link WebDataBinder} for the {@code checkoutForm}
     */
    @InitBinder("checkoutForm")
    public void initBinder(final WebDataBinder binder) {
        binder.addValidators(checkoutValidator);
    }

    // -------------------------------------------------------------------------
    // GET endpoints
    // -------------------------------------------------------------------------

    /**
     * Displays the main checkout page.
     *
     * <p>Retrieves the current user's cart, saved delivery addresses, and
     * supported payment methods, then populates the model before rendering
     * the {@code checkout/checkout} view.</p>
     *
     * @param model the Spring MVC model used to pass attributes to the view
     * @param auth  the {@link Authentication} object for the current principal
     * @return the logical view name {@code "checkout/checkout"}
     */
    @GetMapping("/checkout")
    public String showCheckout(final Model model, final Authentication auth) {
        final String email = auth.getName();
        log.debug("Loading checkout page for user [{}]", email);

        try {
            final CartData cart = cartFacade.getCartForCurrentUser(email);
            final List<AddressData> addresses = customerFacade.getAddresses(email);
            final List<String> paymentMethods = buildPaymentMethods();

            model.addAttribute("cart", cart);
            model.addAttribute("addresses", addresses);
            model.addAttribute("paymentMethods", paymentMethods);
            model.addAttribute("checkoutForm", new CheckoutForm());
        } catch (final Exception ex) {
            log.error("Error loading checkout for user [{}]: {}", email, ex.getMessage(), ex);
            model.addAttribute("errorMessage",
                    "Unable to load checkout information. Please try again later.");
        }

        return "checkout/checkout";
    }

    /**
     * Returns a cost-summary for the current user's cart as a JSON payload.
     *
     * <p>Calculates subtotal, applicable shipping charge, any discount, and
     * the final total. The {@link HttpSession} parameter is available for
     * any session-scoped coupon codes that may have been applied.</p>
     *
     * @param auth    the {@link Authentication} object for the current principal
     * @param session the current HTTP session (available for coupon look-ups)
     * @return a {@link ResponseEntity} wrapping a {@link Map} with keys
     *         {@code subtotal}, {@code shippingCharge}, {@code discount},
     *         and {@code total}
     */
    @GetMapping("/checkout/summary")
    @ResponseBody
    public ResponseEntity<Map<String, Object>> getCheckoutSummary(
            final Authentication auth,
            final HttpSession session) {

        final String email = auth.getName();
        log.debug("Fetching checkout summary for user [{}]", email);

        try {
            final CartData cart = cartFacade.getCartForCurrentUser(email);
            final BigDecimal subtotal = cart != null && cart.getSubtotal() != null
                    ? cart.getSubtotal()
                    : BigDecimal.ZERO;
            final BigDecimal discount = cart != null && cart.getDiscountAmount() != null
                    ? cart.getDiscountAmount()
                    : BigDecimal.ZERO;

            final BigDecimal shipping = subtotal.compareTo(freeShippingThreshold) >= 0
                    ? BigDecimal.ZERO
                    : shippingCharge;

            final BigDecimal total = subtotal.subtract(discount).add(shipping);

            final Map<String, Object> summary = new HashMap<>();
            summary.put("subtotal", subtotal);
            summary.put("shippingCharge", shipping);
            summary.put("discount", discount);
            summary.put("total", total);

            return ResponseEntity.ok(summary);
        } catch (final Exception ex) {
            log.error("Error building checkout summary for user [{}]: {}", email, ex.getMessage(), ex);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
        }
    }

    // -------------------------------------------------------------------------
    // POST endpoints
    // -------------------------------------------------------------------------

    /**
     * Processes the order-placement request submitted from the checkout form.
     *
     * <p>If the form contains validation errors the checkout view is
     * re-rendered so that the user can correct them. Otherwise the order is
     * delegated to {@link OrderFacade#placeOrder} and the user is redirected
     * to the order-success page.</p>
     *
     * @param checkoutForm       the populated and validated checkout form
     * @param bindingResult      holds any validation errors for the form
     * @param auth               the {@link Authentication} object for the current principal
     * @param redirectAttributes used to pass flash messages on redirect
     * @return a redirect to {@code /order/success/{orderCode}} on success, or
     *         the {@code "checkout/checkout"} view on validation failure
     */
    @PostMapping("/checkout/place-order")
    public String placeOrder(
            @jakarta.validation.Valid @ModelAttribute("checkoutForm") final CheckoutForm checkoutForm,
            final BindingResult bindingResult,
            final Authentication auth,
            final RedirectAttributes redirectAttributes,
            final Model model) {

        if (bindingResult.hasErrors()) {
            log.debug("Checkout form has validation errors for user [{}]", auth.getName());
            return "checkout/checkout";
        }

        final String email = auth.getName();
        log.info("Placing order for user [{}] with addressId={}, payment={}",
                email, checkoutForm.getAddressId(), checkoutForm.getPaymentMethod());

        try {
            OrderData order = orderFacade.placeOrder(
                    email,
                    checkoutForm.getAddressId(),
                    checkoutForm.getPaymentMethod(),
                    checkoutForm.getCouponCode());

            if (!"COD".equalsIgnoreCase(checkoutForm.getPaymentMethod())) {
                String rzpOrderId = paymentService.createRazorpayOrder(order.getTotalAmount(), "INR");
                orderFacade.updatePaymentDetails(order.getOrderCode(), rzpOrderId, null, null, "PENDING");
                return "redirect:/checkout/payment/" + order.getOrderCode();
            }

            redirectAttributes.addFlashAttribute("successMessage", "Your order has been placed successfully!");
            return "redirect:/order/success/" + order.getOrderCode();
        } catch (final Exception ex) {
            log.error("Failed to place order for user [{}]: {}", email, ex.getMessage(), ex);
            redirectAttributes.addFlashAttribute("errorMessage", "Failed to place order. Please try again.");
            return "redirect:/checkout";
        }
    }

    @Value("${razorpay.key.id:rzp_test_YourTestKeyIdHere}")
    private String razorpayKeyId;

    @GetMapping("/checkout/payment/{orderCode}")
    public String showPaymentPage(@org.springframework.web.bind.annotation.PathVariable String orderCode, Model model, Authentication auth) {
        OrderData order = orderFacade.getOrderDetails(orderCode);
        if (order == null || !order.getCustomerEmail().equals(auth.getName())) {
            return "redirect:/checkout";
        }
        
        model.addAttribute("razorpayKeyId", razorpayKeyId);
        model.addAttribute("order", order);
        return "checkout/payment";
    }

    @PostMapping("/checkout/verify")
    public String verifyPayment(
            @org.springframework.web.bind.annotation.RequestParam("razorpay_payment_id") String paymentId,
            @org.springframework.web.bind.annotation.RequestParam("razorpay_order_id") String rzpOrderId,
            @org.springframework.web.bind.annotation.RequestParam("razorpay_signature") String signature,
            @org.springframework.web.bind.annotation.RequestParam("orderCode") String orderCode,
            RedirectAttributes redirectAttributes) {
        try {
            if (paymentService.verifySignature(rzpOrderId, paymentId, signature)) {
                orderFacade.updatePaymentDetails(orderCode, rzpOrderId, paymentId, signature, "PAID");
                redirectAttributes.addFlashAttribute("successMessage", "Payment successful!");
                return "redirect:/order/success/" + orderCode;
            } else {
                orderFacade.updatePaymentDetails(orderCode, rzpOrderId, paymentId, signature, "FAILED");
                redirectAttributes.addFlashAttribute("errorMessage", "Payment verification failed.");
                return "redirect:/checkout/payment/" + orderCode;
            }
        } catch (Exception e) {
            log.error("Error verifying payment", e);
            redirectAttributes.addFlashAttribute("errorMessage", "Error verifying payment.");
            return "redirect:/checkout/payment/" + orderCode;
        }
    }

    /**
     * Adds a new delivery address for the authenticated customer.
     *
     * <p>Accepts an {@link AddressData} JSON body, delegates persistence to
     * {@link CustomerFacade#addAddress}, and returns the saved address with
     * HTTP 201 on success or HTTP 400 on failure.</p>
     *
     * @param addressData the address details supplied in the request body
     * @param auth        the {@link Authentication} object for the current principal
     * @return a {@link ResponseEntity} containing the persisted
     *         {@link AddressData} with HTTP 201, or HTTP 400 on error
     */
    @PostMapping("/checkout/add-address")
    @ResponseBody
    public ResponseEntity<AddressData> addAddress(
            @RequestBody final AddressData addressData,
            final Authentication auth) {

        final String email = auth.getName();
        log.debug("Adding new address for user [{}]", email);

        try {
            final AddressData saved = customerFacade.addAddress(email, addressData);
            return ResponseEntity.status(HttpStatus.CREATED).body(saved);
        } catch (final Exception ex) {
            log.error("Failed to add address for user [{}]: {}", email, ex.getMessage(), ex);
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).build();
        }
    }

    // -------------------------------------------------------------------------
    // Private helper methods
    // -------------------------------------------------------------------------

    /**
     * Builds the list of supported payment method identifiers presented to
     * the user on the checkout page.
     *
     * @return an unmodifiable {@link List} of payment-method strings
     */
    private List<String> buildPaymentMethods() {
        return Arrays.asList(
                "CREDIT_CARD",
                "DEBIT_CARD",
                "NET_BANKING",
                "UPI",
                "CASH_ON_DELIVERY",
                "EMI"
        );
    }
}
