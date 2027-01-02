package handler

import (
    "encoding/json"
    "net/http"
	"fmt"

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

	fmt.Println(req)

    user, err := h.authService.CreateUser(
        r.Context(),
        req.Email,
        req.Password,
    )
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