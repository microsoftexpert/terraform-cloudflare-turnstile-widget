# SCOPE.md — terraform-cloudflare-turnstile-widget

## Design intent

Manage a single Turnstile widget as a standalone primitive. Turnstile is a
privacy-preserving CAPTCHA alternative: the widget produces a public sitekey
(embedded in a page) and a secret (used server-side for siteverify). The module
defaults to the adaptive `managed` mode and emits the secret only as a sensitive
output.

## In scope

- `cloudflare_turnstile_widget.this` — one Turnstile widget (single keystone).

## Out of scope / consumed by id

- The web application that embeds the sitekey and calls siteverify — out of band.
- Secret storage — the emitted `secret` is captured into a secrets manager out of band.

## Consumes

| Input | Type | Source module |
|---|---|---|
| account_id | string | the account |
| widget | object({ name, domains, mode?, bot_fight_mode?, clearance_level?, region?, ephemeral_id?, offlabel? }) | caller |

## 🔑 Required Cloudflare API Token Permissions

- Turnstile Read
- Turnstile Write

## Cloudflare Prerequisites

- A Cloudflare account with Turnstile available and its `account_id`.

## Emits

| Output | Description | Consumed by |
|---|---|---|
| id | Widget identifier | audit |
| account_id | Account scope (echoed) | composition |
| name | Widget name | audit |
| sitekey | Public site key | web app (embed) |
| secret | Sensitive secret key | server-side siteverify (secrets manager) |

## Provider gotchas

- `secret` is provider-computed and emitted `sensitive`; the public `sitekey` is safe to embed.
- `region` is immutable after creation.
- `mode` must be `managed`, `non-interactive`, or `invisible`.
- `ephemeral_id` and `offlabel` are Enterprise-only.

## Design decisions

- Per this module suite's secure-by-default convention, `mode` defaults to `managed` (the adaptive, strongest option) and the `secret` output is `sensitive`.
- Per this suite's typing convention, `domains` must be non-empty and `mode` is enum-validated.
- Per this suite's identity convention, the widget `id` is emitted first, with the public `sitekey` and sensitive `secret` on clearly-separated outputs.
- No universal tail: `cloudflare_turnstile_widget` has neither a `tags` nor a `timeouts` field, and none is added.
