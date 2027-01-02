package service

import (
    "context"
    "golang.org/x/crypto/bcrypt"
    "dating-app/backend/pg"
    "dating-app/backend/internal/repository"
)

type AuthService struct {
    users *repository.UserRepository
}

func NewAuthService(users *repository.UserRepository) *AuthService {
    return &AuthService{
        users: users,
    }
}

func (s *AuthService) CreateUser(ctx context.Context, email, password string) (pg.User, error) {
    passwordHash, err := bcrypt.GenerateFromPassword([]byte(password), bcrypt.DefaultCost)

    if err != nil {
        return pg.User{}, err
    }

    return s.users.CreateUser(
        ctx,
        email,
        string(passwordHash),
    )
}