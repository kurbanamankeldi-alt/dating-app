package handler

import (
	"net/mail"
	"unicode"
)

func IsValidUserEmail(email string) bool{
	_, err := mail.ParseAddress(email)
	return err == nil
}

func IsValidPasswordFormat(password string) bool {
	if len(password) <= 8 {
		return false
	}

	hasUpper := false

	for _,r := range password {
		if unicode.IsUpper(r) {
			hasUpper=true
		}
	}	

	hasLower := false
	
	for _,r := range password {
		if unicode.IsLower(r) {
			hasLower=true
		}
	}	

	hasDigit := false

	for _,r := range password {
		if unicode.IsDigit(r) {
			hasDigit=true
		}
	}	

	return hasUpper && hasLower && hasDigit
}