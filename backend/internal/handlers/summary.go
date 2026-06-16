package handlers

import (
	"net/http"

	"github.com/gin-gonic/gin"
)

func PortfolioSummary(c *gin.Context) {
	c.JSON(http.StatusOK, gin.H{
		"engineer": gin.H{
			"name":        "Daniel",
			"role":        "Site Reliability Engineer",
			"specialties": []string{"Kubernetes", "Observability", "GitOps", "Automation"},
		},
		"infrastructure": gin.H{
			"cluster":    "K3s single-node",
			"gitops":     "ArgoCD",
			"monitoring": []string{"Prometheus", "Grafana", "Loki", "Tempo"},
			"platform":   "On-premise",
		},
		"slo": gin.H{
			"availability": "99.99%",
			"latency_p99":  "142ms",
			"error_rate":   "0.01%",
			"mttr":         "<5min",
		},
	})
}
