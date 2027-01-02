package repository

import (
    "context"
    "dating-app/backend/pg"
)

type UserRepository struct {
    queries *pg.Queries
}

func NewUserRepository(q *pg.Queries) *UserRepository {
    return &UserRepository{
        queries: q,
    }
}

func (r *UserRepository) CreateUser(ctx context.Context, email string, passwordHash string) (pg.User, error) {
    return r.queries.CreateUser(ctx, pg.CreateUserParams{
        Email:        email,
        PasswordHash: passwordHash,
    })
}

func (r *UserRepository) GetUserByEmail(ctx context.Context, email string) (pg.User, error) {
    return r.queries.GetUserByEmail(ctx, email)
}