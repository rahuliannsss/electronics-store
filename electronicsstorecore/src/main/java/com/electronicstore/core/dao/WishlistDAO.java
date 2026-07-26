package com.electronicstore.core.dao;

import com.electronicstore.core.model.CustomerModel;
import com.electronicstore.core.model.ProductModel;
import com.electronicstore.core.model.WishlistModel;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

/**
 * WishlistDAO — Data Access Object for WishlistModel.
 */
@Repository
public interface WishlistDAO extends JpaRepository<WishlistModel, Long> {
    List<WishlistModel> findByCustomerOrderByAddedAtDesc(CustomerModel customer);
    boolean existsByCustomerAndProduct(CustomerModel customer, ProductModel product);
    Optional<WishlistModel> findByCustomerAndProduct(CustomerModel customer, ProductModel product);
    void deleteByCustomerAndProduct(CustomerModel customer, ProductModel product);
    Long countByCustomer(CustomerModel customer);
}
