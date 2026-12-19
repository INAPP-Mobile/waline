# Deploy and Host

[![Deploy on Railway](https://railway.app/button.svg)](https://railway.com/deploy/waline-1?utm_campaign=waline)

<img src="https://raw.githubusercontent.com/INAPP-Mobile/waline/main/assets/waline-logo.png" width="240" alt="Waline logo (upstream project logo)" />

Waline is a simple, safe comment system for blogs and static sites (3.1k+ GitHub stars) — an open-source Disqus alternative with markdown comments, likes, pageview counters, emoji reactions, social login, and a moderation dashboard. Visitors can comment with just a nickname and email. One click deploys it as a single service with SQLite persistence and a generated login-token secret.

## About Hosting

This template wraps the official upstream image (`lizheming/waline` v1.44.1), pinned by digest. The stock image listens on a fixed port and expects you to download an empty SQLite database into the data directory by hand; this wrapper honors Railway's injected `$PORT`, seeds the database onto the volume on first boot, and generates the `JWT_TOKEN` secret for you — no Postgres companion and no manual setup steps.

What gets deployed:

- **Waline** — single Node.js service, image pinned by digest, volume at `/data` (SQLite database with comments, users, and pageview counters)
- **Zero-field deploy form** — `JWT_TOKEN` is a generated secret; nothing to type
- **Admin account** — the first account registered at `/ui` becomes the administrator; register it immediately after deploying
- **Live example widget** — the root URL serves a working comment widget, so you can verify the deployment before embedding it

After deploying, register the admin account at `/ui`, then paste the Waline client snippet into your blog with `serverURL` set to your Railway domain. Optionally set `SECURE_DOMAINS` to your blog's domain plus this service's domain to lock embedding down.

## Why Deploy

- **Own your comments** — no Disqus tracking, ads, or third-party cookies on your pages; everything lives in your own SQLite database.
- **Richer than a plain comment box** — markdown with code highlighting and math, likes, reactions, pageview counters, and social login (GitHub, Twitter, Facebook, Google, and more).
- **Moderation built in** — `/ui` dashboard, optional comment audit, Akismet spam filtering, reCAPTCHA/Turnstile/proof-of-work, forbidden words, and per-IP rate limiting.
- **Notifications** — email (SMTP), Telegram, Discord, Lark, WeCom, ServerChan, and QQ notifications for new comments.
- **Pinned and verified** — digest-pinned official image, e2e-tested on the real one-click install path (register admin, post + read back a comment).

## Common Use Cases

- **Static blogs** — add comments to a Hugo/Jekyll/Astro/Hexo site with one script tag.
- **Docs and landing pages** — a feedback thread under each page without a SaaS account.
- **Disqus/Valine exit** — replace the Disqus embed, or migrate Valine data to the Waline server.
- **Pageviews and reactions** — use the counter and reaction APIs on pages that do not need full comments.

## Dependencies for

| Setting | Value |
| --- | --- |
| Runtime | Node.js LTS (official `lizheming/waline` image, slim) |
| Plan | Hobby or above; one service, one volume, well under a few hundred MB RAM |
| Port | Railway's injected `$PORT`, honored on every boot |
| Persistence | Volume `/data` — SQLite database (comments, users, pageview counters) |
| Healthcheck | `GET /` (built-in example widget page, unauthenticated 200) |
| Upstream | `walinejs/waline` v1.44.1 image, GPL-2.0 repo / MIT server package |

| Variable | Value | Notes |
| --- | --- | --- |
| `JWT_TOKEN` | `${{secret(32)}}` | Signs Waline login tokens. Generated once — never needs typing. |
| `SECURE_DOMAINS` | optional | Domains allowed to embed the widget (comma-separated; include your blog + this service). Unset = all domains. |
| `SITE_NAME` / `SITE_URL` / `AUTHOR_EMAIL` | optional | Site identity for notifications/dashboard. `SITE_URL` defaults to the public domain at boot. |
| `COMMENT_AUDIT` / `LOGIN` | optional | Hold comments for approval, or force account login to comment. |
| `AKISMET_KEY` / `RECAPTCHA_V3_*` / `TURNSTILE_*` / `POW_SECRET` | optional | Spam filtering and captcha/proof-of-work anti-spam. |
| `SMTP_*` / `SENDER_*` | optional | Email notifications for new comments. |
| `TG_*` / `DISCORD_WEBHOOK` / `LARK_WEBHOOK` / `WX_PUSH_TOKEN` / `SC_KEY` | optional | Chat notifications (Telegram, Discord, Lark, WeCom, ServerChan). |

Baked into the image: `SQLITE_PATH=/data`, `SITE_NAME=Waline`. Derived at boot: `SITE_URL` from `RAILWAY_PUBLIC_DOMAIN`; SQLite seeded at `/data/waline.sqlite` on first boot only.

### Deployment Dependencies

- One Railway service with a `/data` volume; no database companion needed.
- A public domain (Railway provides one; a custom domain works too).
- Optional: an SMTP server or chat webhook for comment notifications.
