# Waline — Railway wrapper
#
# Upstream: walinejs/waline (GPL-2.0 repo; server package MIT),
# 3.1k+ GitHub stars. A simple, safe comment system for blogs and
# static sites — a Disqus alternative with markdown comments, likes,
# pageview counters, reactions, social login, and a moderation
# dashboard. Visitors can comment with just a nickname and email.
#
# Pin: digest of upstream's official `lizheming/waline:1.44.1`
# image (pushed 2026-12-15, Node LTS slim). Digest-only FROM (no
# tag): Railpack fails to detect a Dockerfile whose FROM carries
# both a tag and a digest, so the digest-only form is required for
# redeploys to keep building (proven 2026-11-05, TimeTagger).
#
# Why this wrapper exists:
# - The stock image listens on a fixed port 8360. ThinkJS takes the
#   port as a CLI argument (`node vanilla.js <port>`), so the
#   entrypoint passes Railway's injected $PORT — the public domain
#   then routes to the port the process actually listens on.
# - SQLite needs a pre-seeded database file: upstream ships an empty
#   `assets/waline.sqlite` (wl_Comment / wl_Users / wl_Counter) that
#   you are expected to download into the data directory by hand.
#   This wrapper bakes that seed in and copies it onto the volume on
#   first boot only, so comments and users persist at
#   /data/waline.sqlite with no Postgres companion service.
# - JWT_TOKEN (signs login tokens) is a generated template secret,
#   so the deploy form asks for nothing. The first account
#   registered at /ui becomes the administrator — register it
#   immediately after deploying.
# - SECURE_DOMAINS is left unset (all domains may embed) so the
#   widget works out of the box; set it to your blog's domain(s)
#   plus this service's domain to lock embedding down.
#
# Healthcheck is "/" — the built-in comment-widget page,
# unauthenticated 200 once the server is up.
# No Docker HEALTHCHECK: Railway's external healthcheckPath is the
# probe.
#
# Memory: a single Node.js process, well under a few hundred MB at
# idle. Hobby plan or above is plenty for a blog comment system.

# lizheming/waline:1.44.1 (2026-12-15)
FROM lizheming/waline@sha256:d679434c2fc9fa8da7d14d6f622e9f74047bd4ae6ad42942781428e0218f4805

LABEL org.opencontainers.image.source="https://github.com/INAPP-Mobile/waline"

# Railway mounts persistent volumes root-owned; run as root so the
# SQLite database on /data is writable.
USER root

ENV NODE_ENV=production \
    SQLITE_PATH=/data \
    SITE_NAME=Waline

COPY seed-waline.sqlite /seed/waline.sqlite
COPY entrypoint.sh /railway-entrypoint.sh
RUN chmod +x /railway-entrypoint.sh

EXPOSE 8360

ENTRYPOINT ["/railway-entrypoint.sh"]
