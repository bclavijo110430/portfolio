package middleware

import (
	"fmt"
	"time"

	"github.com/gin-gonic/gin"
	"github.com/prometheus/client_golang/prometheus"
)

func Metrics(
	requestsTotal *prometheus.CounterVec,
	requestDuration *prometheus.HistogramVec,
) gin.HandlerFunc {
	return func(c *gin.Context) {
		start := time.Now()
		path := c.Request.URL.Path

		c.Next()

		status := c.Writer.Status()
		duration := time.Since(start).Seconds()

		requestsTotal.WithLabelValues(
			c.Request.Method,
			path,
			fmt.Sprintf("%d", status),
		).Inc()

		requestDuration.WithLabelValues(
			c.Request.Method,
			path,
		).Observe(duration)
	}
}
