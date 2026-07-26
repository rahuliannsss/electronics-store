package com.electronicstore.core.dao;

import com.electronicstore.core.model.CouponModel;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

/**
 * CouponDAO — Data Access Object for CouponModel.
 */
@Repository
public interface CouponDAO extends JpaRepository<CouponModel, Long> {
    Optional<CouponModel> findByCodeIgnoreCase(String code);
    List<CouponModel> findByActiveTrue();
    boolean existsByCodeIgnoreCase(String code);
}
