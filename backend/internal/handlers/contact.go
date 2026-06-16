package handlers

import (
	"fmt"
	"log"
	"net/http"
	"os"
	"strings"
	"time"

	"github.com/gin-gonic/gin"
)

type ContactRequest struct {
	Name    string `json:"name" binding:"required"`
	Email   string `json:"email" binding:"required,email"`
	Message string `json:"message" binding:"required"`
}

func Contact(c *gin.Context) {
	var req ContactRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	log.Printf("[CONTACT] New message from %s <%s>: %s", req.Name, req.Email, req.Message[:50])

	webhookURL := os.Getenv("DISCORD_WEBHOOK_URL")
	if webhookURL != "" {
		go sendToDiscord(webhookURL, req)
	}

	c.JSON(http.StatusOK, gin.H{
		"status":  "success",
		"message": "Message received. Thank you!",
	})
}

func sendToDiscord(webhookURL string, req ContactRequest) {
	payload := fmt.Sprintf(`{
		"embeds": [{
			"title": "New Portfolio Contact",
			"fields": [
				{"name": "Name", "value": "%s", "inline": true},
				{"name": "Email", "value": "%s", "inline": true},
				{"name": "Message", "value": "%s"}
			],
			"color": 56208,
			"timestamp": "%s"
		}]
	}`, req.Name, req.Email, req.Message, time.Now().UTC().Format(time.RFC3339))

	resp, err := http.Post(webhookURL, "application/json", strings.NewReader(payload))
	if err != nil {
		log.Printf("[CONTACT] Failed to send Discord notification: %v", err)
		return
	}
	defer resp.Body.Close()

	if resp.StatusCode >= 400 {
		log.Printf("[CONTACT] Discord webhook returned %d", resp.StatusCode)
	}
}
