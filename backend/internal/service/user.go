package service

import (
    "context"
    "dating-app/backend/pg"
)

func CreateUser(ctx context.Context, query *pg.Queries, email string, hash string) (*pg.User, error) {
    newUser, err := query.CreateUser(ctx, pg.CreateUserParams{
        Email: email,
        PasswordHash: hash,
    })
    if err != nil {
        return nil, err
    }
    return &newUser, nil
}
