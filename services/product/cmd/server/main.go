package main

import (
	"context"
	"fmt"
	"log"
	"os"
	"time"

	"github.com/gofiber/fiber/v2"
	"go.mongodb.org/mongo-driver/mongo"
	"go.mongodb.org/mongo-driver/mongo/options"

	"product/internal/docs"
	producthttp "product/internal/http"
	"product/internal/repo"
)

func main() {
	// MongoDB connection
	mongoHost := os.Getenv("MONGO_HOST")
	if mongoHost == "" {
		mongoHost = "mongo"
	}
	mongoPort := os.Getenv("MONGO_PORT")
	if mongoPort == "" {
		mongoPort = "27017"
	}
	mongoDB := os.Getenv("MONGO_DB")
	if mongoDB == "" {
		mongoDB = "product"
	}

	mongoUser := os.Getenv("MONGO_USER")
	mongoPassword := os.Getenv("MONGO_PASSWORD")
	authDB := os.Getenv("MONGO_AUTH_DB")
	if authDB == "" {
		authDB = "admin"
	}

	ctx, cancel := context.WithTimeout(context.Background(), 30*time.Second)
	defer cancel()

	// Build MongoDB connection URI
	var mongoURI string
	if mongoUser != "" && mongoPassword != "" {
		mongoURI = fmt.Sprintf("mongodb://%s:%s@%s:%s/%s?authSource=%s",
			mongoUser, mongoPassword, mongoHost, mongoPort, mongoDB, authDB)
	} else {
		mongoURI = fmt.Sprintf("mongodb://%s:%s/%s", mongoHost, mongoPort, mongoDB)
	}

	log.Printf("Connecting to MongoDB at %s:%s (database: %s)", mongoHost, mongoPort, mongoDB)

	clientOptions := options.Client().ApplyURI(mongoURI)
	clientOptions.SetConnectTimeout(10 * time.Second)
	clientOptions.SetServerSelectionTimeout(10 * time.Second)

	client, err := mongo.Connect(ctx, clientOptions)
	if err != nil {
		log.Fatal("Failed to connect to MongoDB:", err)
	}

	// Verify connection
	ctxPing, cancelPing := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancelPing()
	if err := client.Ping(ctxPing, nil); err != nil {
		log.Fatal("Failed to ping MongoDB:", err)
	}
	log.Println("Successfully connected to MongoDB")

	defer client.Disconnect(ctx)

	db := client.Database(mongoDB)
	productRepo := repo.NewProductRepository(db)
	productHandler := producthttp.NewProductHandler(productRepo)
	adminHandler := producthttp.NewAdminHandler(productRepo)

	// Fiber app
	app := fiber.New()

	// Root route
	app.Get("/", adminHandler.Root)

	// API Routes
	app.Get("/internal/health", productHandler.Health)
	app.Get("/products", productHandler.ListProducts)
	app.Post("/products", productHandler.CreateProduct)
	app.Get("/products/:id", productHandler.GetProduct)
	app.Put("/products/:id", productHandler.UpdateProduct)
	app.Delete("/products/:id", productHandler.DeleteProduct)

	// Admin Routes
	app.Get("/admin", adminHandler.Dashboard)
	app.Get("/admin/products", adminHandler.ListProducts)
	app.Get("/admin/products/:id", adminHandler.ProductDetail)
	app.Post("/admin/products/:id/update", adminHandler.UpdateProduct)
	app.Post("/admin/products/:id/delete", adminHandler.DeleteProduct)

	// Swagger Routes
	app.Get("/swagger", func(c *fiber.Ctx) error {
		page, err := docs.SwaggerHTML()
		if err != nil {
			log.Printf("failed to load swagger html: %v", err)
			return c.Status(fiber.StatusInternalServerError).JSON(fiber.Map{"error": "Failed to load documentation"})
		}
		c.Type("html")
		return c.Send(page)
	})

	app.Get("/swagger/swagger.json", func(c *fiber.Ctx) error {
		spec, err := docs.SwaggerJSON()
		if err != nil {
			log.Printf("failed to load swagger spec: %v", err)
			return c.Status(fiber.StatusInternalServerError).JSON(fiber.Map{"error": "Failed to load documentation"})
		}
		c.Type("json")
		return c.Send(spec)
	})

	// Better Swagger UI redirect
	app.Get("/docs", func(c *fiber.Ctx) error {
		return c.Redirect("/swagger")
	})

	port := ":8080"
	if p := os.Getenv("PORT"); p != "" {
		port = ":" + p
	}

	log.Fatal(app.Listen(port))
}
