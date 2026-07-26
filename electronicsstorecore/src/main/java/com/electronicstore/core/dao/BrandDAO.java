package com.electronicstore.core.dao;

import com.electronicstore.core.model.BrandModel;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

/**
 * BrandDAO — Data Access Object for BrandModel.
 */
@Repository
public interface BrandDAO extends JpaRepository<BrandModel, Long> {
    Optional<BrandModel> findBySlug(String slug);
    Optional<BrandModel> findByName(String name);
    List<BrandModel> findByActiveTrue();
    List<BrandModel> findByNameContainingIgnoreCase(String name);
    boolean existsBySlug(String slug);
}
