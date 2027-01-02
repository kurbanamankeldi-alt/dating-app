package handlers

import (
 "fmt"
 "encoding/json"
 "net/http"

 "dating-app/backend/pg"
 "dating-app/backend/internal/middleware"
 "dating-app/backend/internal/service" 
)


func CreateUser(w http.ResponseWriter, r *http.Request) {
 var user pg.User
 json.NewDecoder(r.Body).Decode(&user)
 fmt.Println(user)

 hashedPassword, err := middleware.HashPassword(user.PasswordHash)

 if err != nil {
	fmt.Println("something incorrect")
 }

 record, err := service.CreateUser(user.Email, hashedPassword)

 if err != nil {
	fmt.Println("something incorrect")
 }

 fmt.Println(record)

 w.WriteHeader(http.StatusCreated)
 json.NewEncoder(w).Encode(user)
}