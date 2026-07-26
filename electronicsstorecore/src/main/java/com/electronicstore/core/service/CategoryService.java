package com.electronicstore.core.service;

import com.electronicstore.core.model.CategoryModel;
import java.util.List;
import java.util.Optional;

/** CategoryService — category tree and management operations. */
public interface CategoryService {
    List<CategoryModel> getAllCategories();
    List<CategoryModel> getTopLevelCategories();
    Optional<CategoryModel> getCategoryBySlug(String slug);
    Optional<CategoryModel> getCategoryById(Long id);
    CategoryModel saveCategory(CategoryModel category);
    void deleteCategory(Long id);
}
