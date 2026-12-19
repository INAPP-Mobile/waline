# Waline

[![Deploy on Railway](https://railway.app/button.svg)](https://railway.com/deploy/waline-1?utm_campaign=waline)

<img src="assets/waline-logo.png" width="240" alt="Waline logo (upstream project logo)" />

Waline is a simple, safe comment system for blogs and static sites (3.1k+ GitHub stars) — an open-source Disqus alternative with markdown comments, likes, pageview counters, emoji reactions, social login, and a moderation dashboard. Visitors can comment with just a nickname and email; no visitor account is required.

This template deploys Waline as a **single service with SQLite persistence and a zero-field deploy form**: the login-token secret is generated for you, the empty database is seeded onto the volume on first boot, and the server honors Railway's injected `$PORT`. No Postgres companion, no manual database download, nothing to type.

## Deploy and Host

1. Click **Deploy on Railway** — the form asks for nothing.
2. Open your new domain and go to **`/ui`** to register the first account. **The first registered account becomes the administrator** — do this immediately after deploying, before sharing the URL.
3. Embed the widget on your blog:

```html
<link rel="stylesheet" href="https://unpkg.com/@waline/client@v3/dist/waline.css" />
<div id="waline"></div>
<script type="module">
  import { init } from 'https://unpkg.com/@waline/client@v3/dist/waline.js';
  init({
    el: '#waline',
    serverURL: 'https://your-domain.up.railway.app',
  });
</script>
```

4. Recommended hardening: set `SECURE_DOMAINS` to your blog's domain plus this service's domain (comma-separated) so only your site can embed the widget, and set `SITE_NAME` / `SITE_URL` / `AUTHOR_EMAIL` for notifications.

The root URL `/` serves a live example widget, so you can verify the deployment (and post a test comment) before embedding it anywhere.

## Why Deploy

- **Own your comments** — no Disqus tracking, ads, or third-party cookies on your pages; comments, users, and pageviews live in your own SQLite database.
- **Richer than a plain comment box** — markdown with code highlighting and math, likes, reactions, pageview counters, image upload hooks, and social login (GitHub, Twitter, Facebook, Google, and more).
- **Moderation built in** — the `/ui` dashboard manages comments and users; optional comment audit, Akismet spam filtering, reCAPTCHA/Turnstile/proof-of-work, forbidden words, and per-IP rate limiting.
- **Notifications** — email (SMTP), Telegram, Discord, Lark, WeCom, ServerChan, and QQ notifications for new comments.
- **Single service, pinned and verified** — official upstream image pinned by digest, SQLite on a volume, e2e-tested on the real one-click install path (register admin, post + read back a comment).

## Common Use Cases

- **Static blogs** — add comments to a Hugo/Jekyll/Astro/Hexo site with one script tag.
- **Docs and landing pages** — a feedback thread under each page without a SaaS account.
- **Disqus/Valine exit** — replace the Disqus embed, or migrate Valine data to the Waline server.
- **Pageviews and reactions** — use Waline's counter and reaction APIs on pages that do not need full comments.

## Configuration

The deploy form is zero-field: `JWT_TOKEN` is a generated secret. Everything below is optional — add variables in the Railway dashboard only if you need them.

| Variable | Value | Notes |
| --- | --- | --- |
| `JWT_TOKEN` | `${{secret(32)}}` | Signs Waline login tokens. Generated once — never needs typing. Changing it logs everyone out. |
| `SECURE_DOMAINS` | optional | Comma-separated domains allowed to embed/call the widget. Unset = all domains. Include your blog domain **and** this service's domain (the `/ui` dashboard calls the API too). |
| `SITE_NAME` / `SITE_URL` / `AUTHOR_EMAIL` | optional | Site identity for notifications and the dashboard. `SITE_URL` defaults to this service's public domain at boot; `SITE_NAME` defaults to `Waline`. |
| `COMMENT_AUDIT` / `LOGIN` | optional | `COMMENT_AUDIT=true` holds new comments for approval. `LOGIN=force` requires an account to comment (default: nickname + email is enough). |
| `IPQPS` / `FORBIDDEN_WORDS` | optional | Per-IP comment rate limit in seconds (default 60) and a comma-separated forbidden-word list. |
| `AKISMET_KEY` | optional | Akismet spam filtering (a shared default key is used when unset). |
| `RECAPTCHA_V3_*` / `TURNSTILE_*` / `POW_SECRET` | optional | reCAPTCHA v3, Cloudflare Turnstile, or proof-of-work anti-spam for the widget and login. |
| `SMTP_*` / `SENDER_*` | optional | Email notifications: `SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`, `SMTP_PASS`, `SMTP_SECURE`, `SENDER_EMAIL`, `SENDER_NAME`. |
| `TG_*` / `DISCORD_WEBHOOK` / `LARK_WEBHOOK` / `WX_PUSH_TOKEN` / `SC_KEY` / `QQ_ID` | optional | Chat notifications via Telegram, Discord, Lark, WeCom, ServerChan, or QQ. |
| `AVATAR_PROXY` / `DISABLE_USERAGENT` / `DISABLE_REGION` | optional | Avatar proxying and privacy toggles for comment metadata. |
| `LEVELS` / `LIKE_INC_MAX` / `MARKDOWN_*` | optional | User level thresholds, max likes per click, and markdown feature toggles (emoji, sub/superscript, TeX engine). |

Baked into the image: `SQLITE_PATH=/data`, `SITE_NAME=Waline`. Derived at boot: `SITE_URL` from `RAILWAY_PUBLIC_DOMAIN` when unset; the SQLite database is seeded at `/data/waline.sqlite` on first boot only.

### Deployment Dependencies

| Setting | Value |
| --- | --- |
| Runtime | Node.js LTS (official `lizheming/waline` image, slim) |
| Plan | Hobby or above; one service, one volume, well under a few hundred MB RAM |
| Port | Railway's injected `$PORT`, honored on every boot |
| Persistence | Volume `/data` — SQLite database (comments, users, pageview counters) |
| Healthcheck | `GET /` (built-in example widget page, unauthenticated 200) |
| Upstream | `walinejs/waline` v1.44.1 image, GPL-2.0 repo / MIT server package |

- One Railway service with a `/data` volume; no database companion needed.
- A public domain (Railway provides one; a custom domain works too).
- Optional: an SMTP server or chat webhook for comment notifications.

Upstream project: [walinejs/waline](https://github.com/walinejs/waline) · Docs: [waline.js.org](https://waline.js.org/en/) · Logo in `assets/` is the upstream project logo.
