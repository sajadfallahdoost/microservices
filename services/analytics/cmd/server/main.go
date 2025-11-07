package main

import (
	"context"
	"database/sql"
	"log"
	"os"
	"time"
	_ "github.com/lib/pq"
	"github.com/gofiber/fiber/v2"
	"analytics/internal/http"
	"analytics/internal/repo"
)

func main() {
	// PostgreSQL connection
	dbHost := os.Getenv("DATABASE_HOST")
	if dbHost == "" {
		dbHost = "postgres-analytics"
	}
	dbPort := os.Getenv("DATABASE_PORT")
	if dbPort == "" {
		dbPort = "5432"
	}
	dbName := os.Getenv("DATABASE_NAME")
	if dbName == "" {
		dbName = "analytics"
	}
	dbUser := os.Getenv("DATABASE_USER")
	if dbUser == "" {
		dbUser = "analytics_user"
	}
	dbPassword := os.Getenv("DATABASE_PASSWORD")
	if dbPassword == "" {
		dbPassword = "analytics_password"
	}
	
	connStr := "postgres://" + dbUser + ":" + dbPassword + "@" + dbHost + ":" + dbPort + "/" + dbName + "?sslmode=disable"
	
	db, err := sql.Open("postgres", connStr)
	if err != nil {
		log.Fatal("Failed to connect to database:", err)
	}
	defer db.Close()
	
	// Test connection
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	
	if err := db.PingContext(ctx); err != nil {
		log.Fatal("Failed to ping database:", err)
	}
	
	// Create tables if they don't exist
	createTables(db)
	
	analyticsRepo := repo.NewAnalyticsRepository(db)
	analyticsHandler := http.NewAnalyticsHandler(analyticsRepo)
	
	// Fiber app
	app := fiber.New()
	
	// Routes
	app.Get("/internal/health", analyticsHandler.Health)
	app.Post("/events", analyticsHandler.CreateEvent)
	app.Get("/events", analyticsHandler.GetEvents)
	app.Get("/metrics", analyticsHandler.GetMetrics)
	app.Post("/metrics", analyticsHandler.CreateMetric)
	
	port := ":8082"
	if p := os.Getenv("PORT"); p != "" {
		port = ":" + p
	}
	
	log.Fatal(app.Listen(port))
}

func createTables(db *sql.DB) {
	eventsTable := `
		CREATE TABLE IF NOT EXISTS events (
			id VARCHAR(50) PRIMARY KEY,
			type VARCHAR(100) NOT NULL,
			user_id VARCHAR(50) NOT NULL,
			data TEXT,
			timestamp TIMESTAMP NOT NULL
		)
	`
	
	metricsTable := `
		CREATE TABLE IF NOT EXISTS metrics (
			id SERIAL PRIMARY KEY,
			name VARCHAR(100) NOT NULL,
			value DECIMAL(18,2) NOT NULL,
			labels TEXT,
			timestamp TIMESTAMP NOT NULL
		)
	`
	
	if _, err := db.Exec(eventsTable); err != nil {
		log.Fatal("Failed to create events table:", err)
	}
	
	if _, err := db.Exec(metricsTable); err != nil {
		log.Fatal("Failed to create metrics table:", err)
	}
}

