package com.electronicstore.core.dao;

import com.electronicstore.core.model.CategoryModel;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

/**
 * CategoryDAO — Data Access Object for CategoryModel.
 */
@Repository
public interface CategoryDAO extends JpaRepository<CategoryModel, Long> {
    Optional<CategoryModel> findBySlug(String slug);
    List<CategoryModel> findByActiveTrue();
    List<CategoryModel> findByParentCategoryIsNullAndActiveTrue();
    List<CategoryModel> findByParentCategory(CategoryModel parent);
    boolean existsBySlug(String slug);
    List<CategoryModel> findAllByOrderBySortOrderAsc();
}
