package docs

import (
	"embed"
)

//go:embed swagger.json swagger.html
var files embed.FS

// SwaggerJSON returns the embedded OpenAPI specification.
func SwaggerJSON() ([]byte, error) {
	return files.ReadFile("swagger.json")
}

// SwaggerHTML returns the embedded Swagger UI page.
func SwaggerHTML() ([]byte, error) {
	return files.ReadFile("swagger.html")
}
