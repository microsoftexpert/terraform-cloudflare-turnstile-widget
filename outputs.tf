output "id" {
  description = "Widget identifier tag (primary cross-module reference)."
  value       = cloudflare_turnstile_widget.this.id
}

output "account_id" {
  description = "Account that owns the widget (echoed for composition)."
  value       = var.account_id
}

output "name" {
  description = "The widget name."
  value       = cloudflare_turnstile_widget.this.name
}

output "sitekey" {
  description = "Public site key to embed in your page's Turnstile widget (not secret)."
  value       = cloudflare_turnstile_widget.this.sitekey
}

output "secret" {
  description = "Secret key used server-side to call the siteverify API. Sensitive — capture out of band into a secrets manager."
  value       = cloudflare_turnstile_widget.this.secret
  sensitive   = true
}
