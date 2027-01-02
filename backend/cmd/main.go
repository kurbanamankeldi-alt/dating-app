package main

import (
    "context"
    "log/slog"
    "os"
    "os/signal"
    "fmt"

    "net/http"
    "github.com/gorilla/mux"

    "github.com/jackc/pgx/v5/pgxpool"
    "dating-app/backend/config"
    "dating-app/backend/pg"

    "dating-app/backend/internal/repository"
    "dating-app/backend/internal/service"
    "dating-app/backend/internal/handlers"
)

func main() {
    // Initialize context
    ctx, cancel := context.WithCancel(context.Background())
    defer cancel()

    // Handle SIGINT (Ctrl+C) for graceful shutdown
    go func() {
        sigChan := make(chan os.Signal, 1)
        signal.Notify(sigChan, os.Interrupt)
        <-sigChan
        cancel()
    }()

    // Create a channel to receive the connection instance
    poolChan := make(chan *pgxpool.Pool)

    // Start the run goroutine to initialize the connection instance
    go run(ctx, poolChan)

    // Wait for the connection instance from the run goroutine
    pool := <-poolChan
    defer pool.Close()

    queries := pg.New(pool)

    // Repository
    userRepo := repository.NewUserRepository(queries)

    // Service
    authService := service.NewAuthService(userRepo)

    // Handler
    authHandler := handler.NewAuthHandler(authService)    

    //adding router and registering handlers
    router := mux.NewRouter()

    router.HandleFunc("/users", authHandler.CreateUser).Methods("POST")    

    fmt.Println("Server starting on :8080")
    http.ListenAndServe(":8080", router)    

}

func run(ctx context.Context, c chan<- *pgxpool.Pool) {
    // Build connection string
    dbConnectionString := config.GetDBConnectionString()

    // Replace with your actual database connection string
    pgxPool, err := pgxpool.New(ctx, dbConnectionString)
    if err != nil {
        slog.Error("Failed to connect to database", "error", err)
        os.Exit(1)
    }

    // Send the connection instance through the channel
    c <- pgxPool
}