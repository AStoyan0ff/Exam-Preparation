output "web_app_url" {
  description = "Public URL of the SoftUniBazar web app."
  value       = "https://${azurerm_linux_web_app.bazar.default_hostname}"
}