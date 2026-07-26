package com.electronicstore.core.dao;

import com.electronicstore.core.model.InventoryModel;
import com.electronicstore.core.model.ProductModel;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

/**
 * InventoryDAO — Data Access Object for InventoryModel.
 */
@Repository
public interface InventoryDAO extends JpaRepository<InventoryModel, Long> {
    Optional<InventoryModel> findByProduct(ProductModel product);
    List<InventoryModel> findByStockQuantityLessThanEqualAndProductActiveTrue(Integer threshold);
}
