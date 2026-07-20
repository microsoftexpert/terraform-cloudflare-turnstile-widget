# ── Keystone: a Turnstile widget ───────────────────────────────────────────────
# The widget's public sitekey and its secret are provider-computed; the secret
# surfaces only as a sensitive output.
resource "cloudflare_turnstile_widget" "this" {
  account_id      = var.account_id
  name            = var.widget.name
  domains         = var.widget.domains
  mode            = var.widget.mode
  bot_fight_mode  = try(var.widget.bot_fight_mode, null)
  clearance_level = try(var.widget.clearance_level, null)
  region          = try(var.widget.region, null)
  ephemeral_id    = try(var.widget.ephemeral_id, null)
  offlabel        = try(var.widget.offlabel, null)
}
