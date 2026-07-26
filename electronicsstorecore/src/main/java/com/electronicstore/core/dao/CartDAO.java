package com.electronicstore.core.dao;

import com.electronicstore.core.model.CartModel;
import com.electronicstore.core.model.CustomerModel;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

/**
 * CartDAO — Data Access Object for CartModel.
 */
@Repository
public interface CartDAO extends JpaRepository<CartModel, Long> {
    Optional<CartModel> findByCustomer(CustomerModel customer);
    Optional<CartModel> findBySessionId(String sessionId);
    void deleteByCustomer(CustomerModel customer);
}
