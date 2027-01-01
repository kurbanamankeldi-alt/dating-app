package handlers

import (
 "encoding/json"
 "fmt"
 "net/http"
 "strconv"

 "github.com/gorilla/mux"
)


func createuser(w http.ResponseWriter, r *http.Request) {
 var user User
 json.NewDecoder(r.Body).Decode(&user)
 user.ID = nextID
 nextID++
 users = append(users, user)
 w.WriteHeader(http.StatusCreated)
 json.NewEncoder(w).Encode(user)
}
