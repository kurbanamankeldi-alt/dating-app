package handler

import (
    "encoding/json"
    "net/http"
	"fmt"
    
    "errors"
    "github.com/jackc/pgx/v5/pgconn"

    "dating-app/backend/internal/service"
)

type AuthHandler struct {
    authService *service.AuthService
}

func NewAuthHandler(s *service.AuthService) *AuthHandler {
    return &AuthHandler{
        authService: s,
    }
}

type CreateUserRequest struct {
    Email    string `json:"email"`
    Password string `json:"password"`
}

func (h *AuthHandler) CreateUser(w http.ResponseWriter, r *http.Request) {
    var req CreateUserRequest

    err := json.NewDecoder(r.Body).Decode(&req)
    if err != nil {
		fmt.Println(err)
        http.Error(w, "Invalid request body", http.StatusBadRequest)
        return
    }

	if !IsValidUserEmail(req.Email) {
        http.Error(w, "Invalid email address", http.StatusBadRequest)
        return
    }

	if !IsValidPasswordFormat(req.Password) {
        http.Error(w, "Invalid password", http.StatusBadRequest)
        return
    }    

    user, err := h.authService.CreateUser(
        r.Context(),
        req.Email,
        req.Password,
    )

     //check if user email exists
    var pgErr *pgconn.PgError

    if errors.As(err, &pgErr) {
        if pgErr.Code == "23505" {
            http.Error(w, "The email address is already in use", http.StatusConflict)
            return
        }
    }

    if err != nil {
		fmt.Println(err)
        http.Error(w, "Could not create user", http.StatusInternalServerError)
        return
    }

    w.Header().Set("Content-Type", "application/json")
    w.WriteHeader(http.StatusCreated)

    json.NewEncoder(w).Encode(map[string]any{
        "id":    user.ID,
        "email": user.Email,
    })
}