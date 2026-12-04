# Deployment Fix Report — 502 Bad Gateway on Inventory Integration Endpoint

**Date:** 2026-11-22
**Host:** EC2 `ip-172-31-19-20` (`ubuntu` user)
**Domain:** https://supplier.petcareplus.tech
**Stack:** Docker Compose — `openboxes-app` (Grails/embedded Tomcat :8080), `openboxes-nginx` (:80/:443), `openboxes-db` (MariaDB)
**Reported failure:** `GET /openboxes/api/integration/inventory/products` returned `502 Bad Gateway` through Nginx.

---

## 1. Symptoms

- `https://supplier.petcareplus.tech/openboxes/api/integration/inventory/products` → `502 Bad Gateway`.
- `openboxes-app` container: `Up` but permanently `(unhealthy)` (observed 22+ minutes).
- `openboxes-nginx` container: stuck in `Created` state — never started.
- `openboxes-db`: `healthy`.

## 2. Root Causes Found

### 2.1 Primary — broken healthcheck matcher (`docker-compose-base.yml`)

The app healthcheck polled `http://127.0.0.1:8080/openboxes/health` and grepped the body for `"status":"ok"`.

- `/openboxes/health` is the **Spring Boot actuator** endpoint and returns `{"status":"UP"}`.
- The `{"status":"ok"}` body belongs to a *different* endpoint: `/openboxes/api/health` (Grails `ApiController.health()`).

The grep never matched → the app was permanently `unhealthy` → `depends_on: app → condition: service_healthy` prevented Nginx from (re)starting → clients saw **502 Bad Gateway**.

### 2.2 Secondary — stale upstream IP after app recreation

`proxy_pass http://app:8080` resolves the `app` hostname once at Nginx startup. If the app container is recreated (new bridge IP) while Nginx keeps running, Nginx proxies to a dead IP → persistent 502 until Nginx restart.

### 2.3 Secondary — healthcheck too strict during JVM pauses

`--max-time 4` / `timeout: 5s` produced `curl: (28) Operation timed out` false negatives during GC/startup.

### 2.4 Follow-up bug — broken login redirect port

After the 502 fix, `GET /openboxes/` redirected to `Location: https://supplier.petcareplus.tech:80/openboxes/auth/login` → `ERR_SSL_PROTOCOL_ERROR` in browsers. The app builds redirects as `scheme://host:port`; it got `https` from `X-Forwarded-Proto` but defaulted the port to 80 (no port in `Host` on the HTTP connector). Fixed by forwarding `X-Forwarded-Port`.

## 3. Changes Made

| File | Change |
|---|---|
| `docker/docker-compose-base.yml` | Healthcheck matcher `"ok"` → `"UP"` (actuator contract); `--max-time 4` → `8`, `timeout 5s` → `10s`. Image default → `rektabuild/supplier-openboxes:local`; `INVENTORY_TO_SUPPLY_TOKEN` made required (`:?`). |
| `docker/docker-compose.yml` | Nginx `depends_on: app → service_healthy`. |
| `docker/docker-compose-hostdb.yml` / `-remotedb.yml` | Same `service_healthy` condition. |
| `docker/nginx/conf.d-https/app.conf` | `resolver 127.0.0.11 valid=30s ipv6=off` + `set $openboxes_upstream http://app:8080` + `proxy_pass $openboxes_upstream` (re-resolves upstream at request time); `proxy_connect/read/send_timeout`; `X-Forwarded-Port $server_port`; `upstream_timing` log format. |
| `docker/nginx/conf.d/app.conf` | Same resilient upstream + headers; fixed malformed `X-Forwarded-For /$remote_addr`. |
| `.gitignore` | Added `.env` (root env file holds `INVENTORY_TO_SUPPLY_TOKEN` — was unprotected). |
| `docker/README.MD` | Documented `UP`-vs-`ok` health contract, `--env-file ../.env` usage, deploy/verify commands. |

## 4. Commits

- `6d1f333` — `Fix 502: app healthcheck matched wrong health body`
- `69ed03d` — `Fix login redirect port: forward X-Forwarded-Port to app`

Both pushed to `origin/main` (SSH remote, key `devin-desktop`).

## 5. Verification (on EC2)

```sh
# Deploy
docker compose --env-file ../.env -f docker-compose.yml -f docker-compose-https.yml up -d --force-recreate app nginx
# → openboxes-db Healthy, openboxes-app Healthy (73s), openboxes-nginx Started

# Health
docker inspect --format '{{.State.Health.Status}}' openboxes-app        # → healthy
curl -si https://supplier.petcareplus.tech/openboxes/health             # → 200 {"status":"UP"}

# Endpoint through Nginx (token stays inside container env, never printed)
docker compose --env-file ../.env -f docker-compose.yml -f docker-compose-https.yml exec -T app \
  sh -c 'curl -si --connect-to supplier.petcareplus.tech:443:nginx:443 \
         -H "Authorization: Bearer $INVENTORY_TO_SUPPLY_TOKEN" \
         "https://supplier.petcareplus.tech/openboxes/api/integration/inventory/products?max=1"'
# → HTTP/1.1 200, Content-Type: application/json

# Auth enforcement
curl without token  → 401 Unauthorized
wrong token         → 401; missing token config → 503; http scheme → 403 (HTTPS required)

# Login redirect (after X-Forwarded-Port fix + nginx -s reload)
curl -si https://supplier.petcareplus.tech/openboxes/ | grep -i location
# → Location: https://supplier.petcareplus.tech/openboxes/auth/login   (no :80)
```

Local resilience test: `--force-recreate app` while Nginx stayed up → transient 502 during app boot, then automatic `200` recovery (DNS re-resolution works).

## 6. Notes / Outstanding Items

- `package-lock.json` and `gradle/wrapper/gradle-wrapper.properties` remain dirty locally — **unrelated** changes (wrapper was bumped to `gradle-9.7.1` by a stray Gradle run; this project builds with 4.10.3). Left uncommitted; revert if undesired.
- `INVENTORY_TO_SUPPLY_TOKEN` is read from the root `.env` via `--env-file ../.env` — never sourced into the shell, never logged. Rotate in both Supplier and Inventory if compromised.
- Nginx access log (`/var/log/nginx/reverse-access.log`) records `upstream_addr`/`upstream_status`/timings with no query strings or auth headers — first place to check for future upstream failures.
