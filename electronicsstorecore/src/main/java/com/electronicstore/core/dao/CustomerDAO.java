package com.electronicstore.core.dao;

import com.electronicstore.core.model.CustomerModel;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.Optional;

/**
 * CustomerDAO — Data Access Object for CustomerModel.
 */
@Repository
public interface CustomerDAO extends JpaRepository<CustomerModel, Long> {
    Optional<CustomerModel> findByEmail(String email);
    boolean existsByEmail(String email);
    boolean existsByPhone(String phone);
    Page<CustomerModel> findByActiveTrueOrderByCreatedAtDesc(Pageable pageable);
    Page<CustomerModel> findAllByOrderByCreatedAtDesc(Pageable pageable);
    Long countByCreatedAtAfter(LocalDateTime date);
    Long countByActiveTrue();
}
