package com.electronicstore.core.service.impl;

import com.electronicstore.core.dao.*;
import com.electronicstore.core.model.*;
import com.electronicstore.core.service.CartService;
import com.electronicstore.core.service.WishlistService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service("wishlistService")
@RequiredArgsConstructor
@Slf4j
@Transactional
public class WishlistServiceImpl implements WishlistService {

    private final WishlistDAO wishlistDAO;
    private final CustomerDAO customerDAO;
    private final ProductDAO productDAO;
    private final CartService cartService;

    @Override
    @Transactional(readOnly = true)
    public List<WishlistModel> getWishlistByCustomer(String email) {
        return customerDAO.findByEmail(email)
            .map(wishlistDAO::findByCustomerOrderByAddedAtDesc)
            .orElse(List.of());
    }

    @Override
    public WishlistModel addToWishlist(String email, Long productId) {
        CustomerModel customer = customerDAO.findByEmail(email)
            .orElseThrow(() -> new IllegalArgumentException("Customer not found"));
        ProductModel product = productDAO.findById(productId)
            .orElseThrow(() -> new IllegalArgumentException("Product not found"));

        if (wishlistDAO.existsByCustomerAndProduct(customer, product)) {
            return wishlistDAO.findByCustomerAndProduct(customer, product).orElseThrow();
        }

        WishlistModel wishlist = WishlistModel.builder()
            .customer(customer).product(product).build();
        log.info("Added product {} to wishlist for {}", productId, email);
        return wishlistDAO.save(wishlist);
    }

    @Override
    public void removeFromWishlist(String email, Long productId) {
        CustomerModel customer = customerDAO.findByEmail(email).orElseThrow();
        ProductModel product = productDAO.findById(productId).orElseThrow();
        wishlistDAO.deleteByCustomerAndProduct(customer, product);
    }

    @Override
    @Transactional(readOnly = true)
    public boolean isInWishlist(String email, Long productId) {
        try {
            CustomerModel customer = customerDAO.findByEmail(email).orElse(null);
            if (customer == null) return false;
            ProductModel product = productDAO.findById(productId).orElse(null);
            if (product == null) return false;
            return wishlistDAO.existsByCustomerAndProduct(customer, product);
        } catch (Exception e) {
            return false;
        }
    }

    @Override
    public void moveToCart(String email, Long productId) {
        cartService.addToCart(email, productId, 1);
        removeFromWishlist(email, productId);
    }

    @Override
    @Transactional(readOnly = true)
    public long getWishlistCount(String email) {
        try {
            return customerDAO.findByEmail(email)
                .map(wishlistDAO::countByCustomer)
                .orElse(0L);
        } catch (Exception e) {
            return 0L;
        }
    }
}
