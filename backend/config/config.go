package config

import (
    "fmt"
    "log/slog"
    "os"
    "regexp"

    "github.com/joho/godotenv"
)

const projectDirName = "backend"

func LoadEnv() {
    projectName := regexp.MustCompile(`^(.*` + projectDirName + `)`)
    currentWorkDirectory, _ := os.Getwd()
    rootPath := projectName.Find([]byte(currentWorkDirectory))

    err := godotenv.Load(string(rootPath) + `/.env`)

    if err != nil {
        slog.Error("Error loading .env file")
    }
}

func GetDBConnectionString() string {
    // Load environment variables from .env
    LoadEnv()

    // Read environment variables
    host := os.Getenv("DB_HOST")
    port := os.Getenv("DB_PORT")
    user := os.Getenv("DB_USER")
    password := os.Getenv("DB_PASSWORD")
    dbname := os.Getenv("DB_NAME")

    if host == "" || port == "" || user == "" || dbname == "" {
        slog.Error("Missing required environment variables for database connection")
        os.Exit(1)
    }

    // Construct the connection string
    return fmt.Sprintf("postgres://%s:%s@%s:%s/%s?sslmode=disable", user, password, host, port, dbname)
}