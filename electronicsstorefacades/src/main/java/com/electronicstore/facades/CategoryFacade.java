package com.electronicstore.facades;

import com.electronicstore.core.model.CategoryModel;
import com.electronicstore.core.service.CategoryService;
import com.electronicstore.core.dao.ProductDAO;
import com.electronicstore.facades.dto.CategoryData;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;

import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

/**
 * CategoryFacade — converts CategoryModel ↔ CategoryData DTO.
 */
@Component
@RequiredArgsConstructor
public class CategoryFacade {

    private final CategoryService categoryService;
    private final ProductDAO productDAO;

    public List<CategoryData> getAllCategories() {
        return categoryService.getAllCategories().stream().map(this::convert).collect(Collectors.toList());
    }

    public List<CategoryData> getTopLevelCategories() {
        return categoryService.getTopLevelCategories().stream().map(this::convert).collect(Collectors.toList());
    }

    public Optional<CategoryData> getCategoryBySlug(String slug) {
        return categoryService.getCategoryBySlug(slug).map(this::convert);
    }

    public CategoryData saveCategory(CategoryData data) {
        CategoryModel m = new CategoryModel();
        m.setName(data.getName());
        m.setSlug(data.getSlug());
        m.setDescription(data.getDescription());
        m.setImageUrl(data.getImageUrl());
        m.setSortOrder(data.getSortOrder());
        m.setActive(data.isActive());
        if (data.getParentCategoryId() != null) {
            categoryService.getCategoryById(data.getParentCategoryId()).ifPresent(m::setParentCategory);
        }
        return convert(categoryService.saveCategory(m));
    }

    public void deleteCategory(Long id) {
        categoryService.deleteCategory(id);
    }

    public CategoryData convert(CategoryModel c) {
        if (c == null) return null;
        long productCount = 0;
        try {
            productCount = productDAO.countByCategory(c);
        } catch (Exception ignored) {}

        return CategoryData.builder()
                .id(c.getId())
                .name(c.getName())
                .slug(c.getSlug())
                .description(c.getDescription())
                .imageUrl(c.getImageUrl())
                .parentCategoryId(c.getParentCategory() != null ? c.getParentCategory().getId() : null)
                .parentCategoryName(c.getParentCategory() != null ? c.getParentCategory().getName() : null)
                .active(c.isActive())
                .sortOrder(c.getSortOrder() != null ? c.getSortOrder() : 0)
                .productCount(productCount)
                .build();
    }
}
