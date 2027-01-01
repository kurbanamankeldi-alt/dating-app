package repo

import (
    "context"

    "github.com/jackc/pgx/v5/pgtype"
    "dating-app/backend/pg"
)

func CreateUser(ctx context.Context, query *pg.Queries, email string, passwordHash string) (*pg.User, error) {
    newUser, err := query.CreateUser(ctx, pg.CreateUserParams{
        Email: name,
        PasswordHash: passwordHash,
    })
    if err != nil {
        return nil, err
    }
    return &newUser, nil
}