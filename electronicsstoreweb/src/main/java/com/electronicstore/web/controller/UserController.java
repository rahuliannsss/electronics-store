package com.electronicstore.web.controller;

import com.electronicstore.facades.CustomerFacade;
import com.electronicstore.facades.OrderFacade;
import com.electronicstore.facades.dto.CustomerData;
import com.electronicstore.facades.dto.OrderData;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestParam;

import java.util.Optional;

@Controller
@PreAuthorize("hasRole('ROLE_CUSTOMER')")
@Slf4j
public class UserController {

    @Autowired
    private CustomerFacade customerFacade;

    @Autowired
    private OrderFacade orderFacade;

    @GetMapping("/profile")
    public String profilePage(Authentication auth, Model model) {
        String email = auth.getName();
        Optional<CustomerData> customerOpt = customerFacade.findByEmail(email);
        
        if (customerOpt.isPresent()) {
            model.addAttribute("customer", customerOpt.get());
            return "user/profile";
        }
        
        return "redirect:/login?logout=true";
    }

    @GetMapping("/orders")
    public String ordersPage(@RequestParam(defaultValue = "0") int page,
                             @RequestParam(defaultValue = "10") int size,
                             Authentication auth,
                             Model model) {
        String email = auth.getName();
        Pageable pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "placedAt"));
        Page<OrderData> orders = orderFacade.getOrdersForCustomer(email, pageable);
        
        model.addAttribute("orders", orders);
        
        // Needed by sidebar in orders.jsp
        customerFacade.findByEmail(email).ifPresent(c -> model.addAttribute("customer", c));
        
        return "user/orders";
    }

    @GetMapping("/orders/{orderCode}")
    public String orderDetailPage(@PathVariable String orderCode, Authentication auth, Model model) {
        String email = auth.getName();
        Optional<OrderData> orderOpt = orderFacade.getOrderByCode(orderCode);
        
        if (orderOpt.isPresent() && email.equals(orderOpt.get().getCustomerEmail())) {
            model.addAttribute("order", orderOpt.get());
            // Needed by sidebar in order-detail.jsp
            customerFacade.findByEmail(email).ifPresent(c -> model.addAttribute("customer", c));
            return "user/order-detail";
        }
        
        return "redirect:/orders";
    }
}
