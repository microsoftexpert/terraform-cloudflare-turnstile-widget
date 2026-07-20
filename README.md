# 🤖 Cloudflare **Turnstile Widget** Terraform Module

> Manage a Cloudflare **Turnstile** widget (a privacy-preserving CAPTCHA alternative) — targeting `cloudflare/cloudflare ~> 5.0`.

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.12.0-7B42BC?logo=terraform&logoColor=white)
![Provider](https://img.shields.io/badge/cloudflare%2Fcloudflare-~%3E%205.0-F38020?logo=cloudflare&logoColor=white)
![Module Version](https://img.shields.io/badge/module-v1.0.0-1F6FEB)
![Type](https://img.shields.io/badge/type-standalone-8957E5)
![Resources](https://img.shields.io/badge/resources-1-2E7D32)

## 🧩 Overview

This module manages one `cloudflare_turnstile_widget`:

- 🤖 **Bot mitigation** — a frictionless challenge that protects forms and logins.
- 🔑 **Public sitekey + secret** — the `sitekey` embeds in your page; the `secret` (emitted **sensitive**) calls the siteverify API server-side.
- 🛡️ **Managed by default** — the widget defaults to Cloudflare's adaptive `managed` mode.

> 💡 **Why it matters:** Turnstile keeps bots off your endpoints without the friction (or privacy cost) of traditional CAPTCHAs. Defaulting to `managed` mode gives the strongest adaptive protection unless you deliberately choose a lighter mode.

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support
in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules
actively maintained and continually improving. Thank you for being part of the community!

## 🗺️ Where this fits in the family

```mermaid
graph LR
  acct["Cloudflare account (account_id)"]:::ext
  ts["terraform-cloudflare-turnstile-widget (this module)"]:::this
  res["cloudflare_turnstile_widget"]:::keystone
  app["Web app (embeds sitekey)"]:::ext
  sm["Secrets manager (secret, out of band)"]:::ext

  acct -->|"account_id"| ts
  ts -->|"manages"| res
  ts -->|"public sitekey"| app
  ts -->|"sensitive secret"| sm

  classDef this fill:#F38020,color:#fff,stroke:#F38020;
  classDef keystone fill:#FBAD41,color:#000,stroke:#FBAD41;
  classDef ext fill:#eeeeff,color:#333,stroke:#9999ff;
```

## 🧬 What this module builds

```mermaid
graph TD
  aid["account_id"]:::in
  w["widget = name, domains, mode, bot_fight_mode"]:::in
  this["cloudflare_turnstile_widget.this"]:::this
  oid["output: id"]:::out
  osk["output: sitekey (public)"]:::out
  osc["output: secret (sensitive)"]:::out

  aid --> this
  w --> this
  this --> oid
  this --> osk
  this --> osc

  classDef this fill:#F38020,color:#fff,stroke:#F38020;
  classDef in fill:#f5f5f5,color:#333,stroke:#cccccc;
  classDef out fill:#eeeeff,color:#333,stroke:#9999ff;
```

**Resource inventory**

| Resource | Name | Cardinality | Role |
|---|---|---|---|
| `cloudflare_turnstile_widget` | `this` | 1 (keystone) | A Turnstile widget. |

## ✅ Provider / Versions

| Requirement | Value |
|---|---|
| Terraform | `>= 1.12.0` |
| Provider | `cloudflare/cloudflare ~> 5.0` |
| Provider block | **None** — the caller configures the provider and supplies `CLOUDFLARE_API_TOKEN` out of band. |
| Scope | `account_id` (per-resource input, not provider config). |

**Schema notes that bite** (verified against the live provider schema):

- 🔒 **`secret` is emitted sensitive.** Capture it out of band for the siteverify call; the `sitekey` is public and safe to embed.
- 🔒 **`region` is immutable** after creation.
- ⚠️ **`mode` must be `managed`, `non-interactive`, or `invisible`.** This module defaults to `managed` (strongest, adaptive).
- ℹ️ **`domains` limits where the widget is valid.** Empty is rejected; list every hostname that embeds it.
- ℹ️ **`ephemeral_id` and `offlabel` are Enterprise-only.**

## 🔑 Required Cloudflare API Token Permissions

- `Turnstile` · **Read**
- `Turnstile` · **Write**

## Cloudflare Prerequisites

- A Cloudflare account with Turnstile available, and its `account_id`.

## 📁 Module Structure

```
terraform-cloudflare-turnstile-widget/
├── providers.tf     # terraform{} + required_providers (cloudflare ~> 5.0); no provider block
├── variables.tf     # account_id + widget{} — managed mode default, domains required
├── main.tf          # cloudflare_turnstile_widget.this
├── outputs.tf       # id first, then account_id, name, sitekey, secret (sensitive)
├── README.md        # this document
├── SCOPE.md         # cross-module contract
├── LICENSE          # MIT
└── .gitignore       # canonical library ignore set
```

## ⚙️ Quick Start

```hcl
provider "cloudflare" {}
# export CLOUDFLARE_API_TOKEN=... (scoped to Turnstile)

module "login_widget" {
  source     = "git::https://github.com/microsoftexpert/terraform-cloudflare-turnstile-widget.git?ref=v1.0.0"
  account_id = var.cloudflare_account_id
  widget = {
    name    = "login-form"
    domains = ["example.com", "www.example.com"]
  }
}

output "sitekey" { value = module.login_widget.sitekey }
```

## 🔌 Cross-Module Contract

**Consumes**

| Input | Type | Typical source |
|---|---|---|
| `account_id` | `string` | the account |
| `widget` | `object({...})` | caller |

**Emits**

| Output | Description | Consumed by |
|---|---|---|
| `id` | Widget identifier | audit |
| `account_id` | Account scope (echoed) | composition |
| `name` | Widget name | audit |
| `sitekey` | Public site key | web app (embed) |
| `secret` | **Sensitive** secret key | server-side siteverify (secrets manager) |

## 📚 Example Library

<details><summary><strong>1 · Minimal (managed mode)</strong></summary>

```hcl
module "widget" {
  source     = "git::https://github.com/microsoftexpert/terraform-cloudflare-turnstile-widget.git?ref=v1.0.0"
  account_id = var.cloudflare_account_id
  widget     = { name = "signup", domains = ["example.com"] }
}
```

> 🛡️ Defaults to `managed` mode — Cloudflare adapts the challenge to the visitor's risk.
</details>

<details><summary><strong>2 · Non-interactive mode</strong></summary>

```hcl
module "widget" {
  source     = "git::https://github.com/microsoftexpert/terraform-cloudflare-turnstile-widget.git?ref=v1.0.0"
  account_id = var.cloudflare_account_id
  widget     = { name = "api-gate", domains = ["api.example.com"], mode = "non-interactive" }
}
```

</details>

<details><summary><strong>3 · Invisible mode</strong></summary>

```hcl
module "widget" {
  source     = "git::https://github.com/microsoftexpert/terraform-cloudflare-turnstile-widget.git?ref=v1.0.0"
  account_id = var.cloudflare_account_id
  widget     = { name = "background-check", domains = ["example.com"], mode = "invisible" }
}
```

> ℹ️ Invisible mode challenges without any visible widget — use where UX must stay uninterrupted.
</details>

<details><summary><strong>4 · Multiple domains</strong></summary>

```hcl
module "widget" {
  source     = "git::https://github.com/microsoftexpert/terraform-cloudflare-turnstile-widget.git?ref=v1.0.0"
  account_id = var.cloudflare_account_id
  widget     = { name = "multi", domains = ["example.com", "app.example.com", "checkout.example.com"] }
}
```

</details>

<details><summary><strong>5 · With bot fight mode</strong></summary>

```hcl
module "widget" {
  source     = "git::https://github.com/microsoftexpert/terraform-cloudflare-turnstile-widget.git?ref=v1.0.0"
  account_id = var.cloudflare_account_id
  widget     = { name = "hardened", domains = ["example.com"], bot_fight_mode = true }
}
```

> 🛡️ `bot_fight_mode` issues computationally expensive challenges to likely bots.
</details>

<details><summary><strong>6 · Reading sitekey (public) and secret (sensitive)</strong></summary>

```hcl
module "widget" {
  source     = "git::https://github.com/microsoftexpert/terraform-cloudflare-turnstile-widget.git?ref=v1.0.0"
  account_id = var.cloudflare_account_id
  widget     = { name = "form", domains = ["example.com"] }
}

output "sitekey" { value = module.widget.sitekey }
output "secret" {
  value     = module.widget.secret
  sensitive = true
}
```

</details>

<details><summary><strong>7 · Many widgets from one definition (for_each)</strong></summary>

```hcl
locals {
  widgets = {
    login  = ["example.com"]
    signup = ["example.com", "www.example.com"]
  }
}

module "widgets" {
  source     = "git::https://github.com/microsoftexpert/terraform-cloudflare-turnstile-widget.git?ref=v1.0.0"
  for_each   = local.widgets
  account_id = var.cloudflare_account_id
  widget     = { name = each.key, domains = each.value }
}
```

</details>

<details><summary><strong>8 · Region-pinned widget</strong></summary>

```hcl
module "widget" {
  source     = "git::https://github.com/microsoftexpert/terraform-cloudflare-turnstile-widget.git?ref=v1.0.0"
  account_id = var.cloudflare_account_id
  widget     = { name = "regional", domains = ["example.cn"], region = "china" }
}
```

> 🔒 `region` is immutable — set it deliberately at creation.
</details>

<details><summary><strong>9 · Enterprise off-label (no Cloudflare branding)</strong></summary>

```hcl
module "widget" {
  source     = "git::https://github.com/microsoftexpert/terraform-cloudflare-turnstile-widget.git?ref=v1.0.0"
  account_id = var.cloudflare_account_id
  widget     = { name = "whitelabel", domains = ["example.com"], offlabel = true }
}
```

</details>

<details><summary><strong>10 · Ephemeral id in siteverify (Enterprise)</strong></summary>

```hcl
module "widget" {
  source     = "git::https://github.com/microsoftexpert/terraform-cloudflare-turnstile-widget.git?ref=v1.0.0"
  account_id = var.cloudflare_account_id
  widget     = { name = "eph", domains = ["example.com"], ephemeral_id = true }
}
```

</details>

<details><summary><strong>11 · Feeding the sitekey into app configuration</strong></summary>

```hcl
module "widget" {
  source     = "git::https://github.com/microsoftexpert/terraform-cloudflare-turnstile-widget.git?ref=v1.0.0"
  account_id = var.cloudflare_account_id
  widget     = { name = "app-login", domains = ["app.example.com"] }
}

# Publish the public sitekey to the frontend build; keep the secret in a vault.
output "turnstile_sitekey" { value = module.widget.sitekey }
```

</details>

<details><summary><strong>12 · 🏗️ End-to-end composition — widget wired to app config + secret to a vault</strong></summary>

```hcl
provider "cloudflare" {}

variable "cloudflare_account_id" { type = string }

module "signup_widget" {
  source     = "git::https://github.com/microsoftexpert/terraform-cloudflare-turnstile-widget.git?ref=v1.0.0"
  account_id = var.cloudflare_account_id
  widget = {
    name           = "signup-prod"
    domains        = ["example.com", "www.example.com"]
    mode           = "managed"
    bot_fight_mode = true
  }
}

# Public: safe to bake into the frontend.
output "turnstile_sitekey" { value = module.signup_widget.sitekey }

# Sensitive: route into your secrets manager, not into frontend config.
output "turnstile_secret" {
  value     = module.signup_widget.secret
  sensitive = true
}
```

> 🏗️ The public sitekey and the sensitive secret leave the module through clearly-separated outputs — one for the page, one for the vault.
</details>

## 📥 Inputs

| Name | Type | Required | Default | Description |
|---|---|:--:|---|---|
| `account_id` | `string` | ✅ | — | Account that owns the widget. |
| `widget` | `object({...})` | ✅ | — | Widget definition; `domains` required. |

<details><summary><strong>Full input schema (from <code>variables.tf</code>)</strong></summary>

```hcl
variable "widget" {
  type = object({
    name            = string
    domains         = list(string)
    mode            = optional(string, "managed") # managed | non-interactive | invisible
    bot_fight_mode  = optional(bool)
    clearance_level = optional(string)
    region          = optional(string) # immutable
    ephemeral_id    = optional(bool)    # Enterprise
    offlabel        = optional(bool)    # Enterprise
  })
  # validation: name non-empty; domains non-empty; mode enum
}
```

</details>

## 🧾 Outputs

| Output | Description | Notes |
|---|---|---|
| `id` | Widget identifier | Primary reference. |
| `account_id` | Account scope (echoed) | For composition. |
| `name` | Widget name | — |
| `sitekey` | Public site key | Safe to embed. |
| `secret` | Secret key | **Sensitive**; server-side only. |

## 🧠 Architecture Notes

- **Public vs secret.** The `sitekey` is meant for the browser; the `secret` is server-side and is marked `sensitive`. Keeping them in separate outputs makes the "which goes where" decision explicit.
- **Managed by default.** `mode` defaults to `managed` — the adaptive challenge — so the safest option is the zero-config one.
- **Immutable region.** `region` can't change after creation; choose it once.

## 🧱 Design Principles

| Concern | Secure default | How to opt out (deliberately) |
|---|---|---|
| `widget.mode` | `managed` (adaptive, strongest) | Set `non-interactive` / `invisible`. |
| `secret` output | `sensitive = true` | n/a — the secret is never printed in plaintext. |
| `domains` | Required, non-empty | n/a — an unbounded widget is rejected. |

## 🚀 Runbook

```bash
terraform init -backend=false
terraform validate
terraform fmt -check
```

- Pin by immutable tag `?ref=v1.0.0`, never a branch.

## 🧪 Testing

- ✅ `terraform validate` — parses `widget`, enforces non-empty `domains` and the `mode` enum.
- ✅ `terraform fmt -check` — canonical formatting.
- ⛔ Not offline: region availability and Enterprise-only flags are only checked at a real `plan`/`apply`.

## 💬 Example Output

```text
$ terraform output
account_id = "023e105f4ecef8ad9ca31a8372d0c353"
id         = "0x4AAAAAAA..."
name       = "login-form"
secret     = <sensitive>
sitekey    = "0x4AAAAAAABkMYinukE8nzY"
```

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `widget.mode must be one of ...` | Bad mode | Use managed / non-interactive / invisible. |
| `widget.domains must list at least one hostname` | Empty domains | List the embedding hostnames. |
| Widget rejects a domain | Domain not in `domains` | Add the hostname to `domains`. |
| Region won't change | `region` is immutable | Recreate the widget for a new region. |
| Provider auth error | No/insufficient token | Configure the provider with a Turnstile token. |

## 🔗 Related Docs

- Cloudflare provider — [`cloudflare_turnstile_widget`](https://registry.terraform.io/providers/cloudflare/cloudflare/latest/docs/resources/turnstile_widget)
- This module's `SCOPE.md` — the cross-module contract.

---

> 🧡 *"Infrastructure as Code should be standardized, consistent, and secure."*
