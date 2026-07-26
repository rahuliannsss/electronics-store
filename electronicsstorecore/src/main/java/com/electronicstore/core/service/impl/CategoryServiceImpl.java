package com.electronicstore.core.service.impl;

import com.electronicstore.core.dao.CategoryDAO;
import com.electronicstore.core.model.CategoryModel;
import com.electronicstore.core.service.CategoryService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.List;
import java.util.Optional;

@Service("categoryService")
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class CategoryServiceImpl implements CategoryService {

    private final CategoryDAO categoryDAO;

    @Override
    public List<CategoryModel> getAllCategories() {
        return categoryDAO.findAllByOrderBySortOrderAsc();
    }

    @Override
    public List<CategoryModel> getTopLevelCategories() {
        return categoryDAO.findByParentCategoryIsNullAndActiveTrue();
    }

    @Override
    public Optional<CategoryModel> getCategoryBySlug(String slug) {
        return categoryDAO.findBySlug(slug);
    }

    @Override
    public Optional<CategoryModel> getCategoryById(Long id) {
        return categoryDAO.findById(id);
    }

    @Override
    @Transactional
    public CategoryModel saveCategory(CategoryModel category) {
        return categoryDAO.save(category);
    }

    @Override
    @Transactional
    public void deleteCategory(Long id) {
        categoryDAO.deleteById(id);
    }
}
