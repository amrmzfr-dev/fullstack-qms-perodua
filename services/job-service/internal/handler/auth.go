package handler

import (
	"net/http"

	"github.com/gin-gonic/gin"
)

func ValidatePCircleToken(c *gin.Context) {
	auth := c.GetHeader("Authorization")
	if auth == "" {
		c.AbortWithStatusJSON(http.StatusUnauthorized, gin.H{"error": "missing bearer token", "code": "unauthorized"})
		return
	}
	c.Next()
}
