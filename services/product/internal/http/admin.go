package http

import (
	"context"
	"fmt"
	"html/template"
	"strconv"

	"github.com/gofiber/fiber/v2"
	"go.mongodb.org/mongo-driver/bson/primitive"
	"product/internal/domain"
	"product/internal/repo"
)

type AdminHandler struct {
	repo *repo.ProductRepository
}

func NewAdminHandler(repo *repo.ProductRepository) *AdminHandler {
	return &AdminHandler{repo: repo}
}

// Dashboard shows statistics and recent products
func (h *AdminHandler) Dashboard(c *fiber.Ctx) error {
	ctx := context.Background()

	// Get all products for stats
	products, err := h.repo.List(ctx, 1000, 0) // Get all for stats
	if err != nil {
		// Return error page with helpful message
		return c.Status(500).SendString(fmt.Sprintf("Failed to load products: %v<br><br>Make sure MongoDB is connected and running.", err))
	}

	// Calculate statistics (handle empty products)
	totalProducts := len(products)
	var totalInventory int
	var totalValue float64
	var lowStockCount int
	categories := make(map[string]int)

	for _, p := range products {
		totalInventory += p.Inventory
		totalValue += p.Price * float64(p.Inventory)
		if p.Inventory < 10 {
			lowStockCount++
		}
		categories[p.Category]++
	}

	// Get recent products (last 10)
	var recentProducts []*domain.Product
	if len(products) > 10 {
		recentProducts = products[:10]
	} else if products != nil {
		recentProducts = products
	} else {
		recentProducts = []*domain.Product{}
	}

	stats := map[string]interface{}{
		"total_products":  totalProducts,
		"total_inventory": totalInventory,
		"total_value":     totalValue,
		"low_stock_count": lowStockCount,
		"categories":      len(categories),
		"products":        recentProducts,
	}

	return h.renderTemplate(c, "dashboard", stats)
}

// ListProducts shows all products with pagination
func (h *AdminHandler) ListProducts(c *fiber.Ctx) error {
	ctx := context.Background()

	page, _ := strconv.ParseInt(c.Query("page", "1"), 10, 64)
	perPage := int64(20)
	offset := (page - 1) * perPage

	products, err := h.repo.List(ctx, perPage, offset)
	if err != nil {
		return c.Status(500).SendString("Failed to load products")
	}

	// Get total count for pagination
	allProducts, _ := h.repo.List(ctx, 1000, 0)
	totalPages := (int64(len(allProducts)) + perPage - 1) / perPage

	data := map[string]interface{}{
		"products":    products,
		"current_page": page,
		"total_pages":  totalPages,
	}

	return h.renderTemplate(c, "products", data)
}

// ProductDetail shows a single product
func (h *AdminHandler) ProductDetail(c *fiber.Ctx) error {
	ctx := context.Background()

	idStr := c.Params("id")
	id, err := primitive.ObjectIDFromHex(idStr)
	if err != nil {
		return c.Status(400).SendString("Invalid product ID")
	}

	product, err := h.repo.GetByID(ctx, id)
	if err != nil {
		return c.Status(404).SendString("Product not found")
	}

	data := map[string]interface{}{
		"product": product,
	}

	return h.renderTemplate(c, "product_detail", data)
}

// UpdateProduct handles product updates from admin form
func (h *AdminHandler) UpdateProduct(c *fiber.Ctx) error {
	ctx := context.Background()

	idStr := c.Params("id")
	id, err := primitive.ObjectIDFromHex(idStr)
	if err != nil {
		return c.Status(400).SendString("Invalid product ID")
	}

	// Parse form data
	name := c.FormValue("name")
	description := c.FormValue("description")
	priceStr := c.FormValue("price")
	category := c.FormValue("category")
	inventoryStr := c.FormValue("inventory")

	updateReq := &domain.UpdateProductRequest{}

	if name != "" {
		updateReq.Name = &name
	}
	if description != "" {
		updateReq.Description = &description
	}
	if priceStr != "" {
		if price, err := strconv.ParseFloat(priceStr, 64); err == nil {
			updateReq.Price = &price
		}
	}
	if category != "" {
		updateReq.Category = &category
	}
	if inventoryStr != "" {
		if inventory, err := strconv.Atoi(inventoryStr); err == nil {
			updateReq.Inventory = &inventory
		}
	}

	product, err := h.repo.Update(ctx, id, updateReq)
	if err != nil {
		return c.Status(500).SendString("Failed to update product")
	}

	data := map[string]interface{}{
		"product": product,
		"message": "Product updated successfully",
	}

	return h.renderTemplate(c, "product_detail", data)
}

// DeleteProduct deletes a product
func (h *AdminHandler) DeleteProduct(c *fiber.Ctx) error {
	ctx := context.Background()

	idStr := c.Params("id")
	id, err := primitive.ObjectIDFromHex(idStr)
	if err != nil {
		return c.Status(400).SendString("Invalid product ID")
	}

	err = h.repo.Delete(ctx, id)
	if err != nil {
		return c.Status(500).SendString("Failed to delete product")
	}

	return c.Redirect("/admin/products?message=Product deleted successfully")
}

// renderTemplate renders HTML templates
func (h *AdminHandler) renderTemplate(c *fiber.Ctx, name string, data map[string]interface{}) error {
	// Define template functions
	funcMap := template.FuncMap{
		"add": func(a, b int64) int64 {
			return a + b
		},
		"sub": func(a, b int64) int64 {
			return a - b
		},
	}

	// Parse base template
	tmpl := template.New("base.html").Funcs(funcMap)
	
	// Try to parse the template file (templates are in /root/templates in container)
	templatePath := fmt.Sprintf("templates/admin/%s.html", name)
	tmpl, err := tmpl.ParseFiles("templates/admin/base.html", templatePath)
	if err != nil {
		// If templates not found, return simple HTML response
		return c.SendString(fmt.Sprintf("Template error: %v<br>Make sure templates are in the templates/admin directory", err))
	}

	c.Type("html")
	return tmpl.Execute(c, data)
}

// Root handler for /
func (h *AdminHandler) Root(c *fiber.Ctx) error {
	return c.JSON(fiber.Map{
		"service":  "Product Service",
		"version":   "1.0.0",
		"endpoints": fiber.Map{
			"health":   "/internal/health",
			"products": "/products",
			"swagger":  "/swagger",
			"admin":    "/admin",
		},
	})
}

