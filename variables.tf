variable "account_id" {
  type        = string
  description = <<-EOT
    Identifier of the Cloudflare account that owns this Turnstile widget.

    Per-resource scope anchor (a normal module input), not provider
    configuration — the provider block never carries an account.
  EOT

  validation {
    condition     = length(var.account_id) > 0
    error_message = "account_id must be a non-empty Cloudflare account identifier."
  }
}

variable "widget" {
  description = <<-EOT
    The Turnstile widget (CAPTCHA alternative) to manage. The widget produces a
    public sitekey (embed in your page) and a secret (used server-side for
    siteverify). The secret is emitted as a sensitive output; it is never an input.

    object({
      name            = string                    # human-readable widget name (REQUIRED)
      domains         = list(string)               # hostnames allowed to use the widget (REQUIRED, non-empty)
      mode            = optional(string, "managed")  # SECURE DEFAULT "managed": adaptive challenge.
                                                    #   also: "non-interactive" | "invisible"
      bot_fight_mode  = optional(bool)             # issue costly challenges to likely bots
      clearance_level = optional(string)           # challenge clearance level when embedded on a Cloudflare site
      region          = optional(string)           # widget region (immutable after creation)
      ephemeral_id    = optional(bool)             # return an ephemeral id in siteverify (Enterprise)
      offlabel        = optional(bool)             # hide Cloudflare branding (Enterprise)
    })
  EOT
  type = object({
    name            = string
    domains         = list(string)
    mode            = optional(string, "managed")
    bot_fight_mode  = optional(bool)
    clearance_level = optional(string)
    region          = optional(string)
    ephemeral_id    = optional(bool)
    offlabel        = optional(bool)
  })

  validation {
    condition     = length(var.widget.name) > 0
    error_message = "widget.name must be a non-empty widget name."
  }

  validation {
    condition     = length(var.widget.domains) > 0
    error_message = "widget.domains must list at least one hostname allowed to use the widget."
  }

  validation {
    condition     = contains(["managed", "non-interactive", "invisible"], var.widget.mode)
    error_message = "widget.mode must be one of: managed, non-interactive, invisible."
  }
}
