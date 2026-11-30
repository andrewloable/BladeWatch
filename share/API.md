# BladeWatch share server: wire contract

The contract between the share server (`share/server`), its web pages (`share/web`) and the car
(`ShareServerClient` in the service host). JSON over HTTPS. Times are epoch milliseconds. Every
error is `{"error": "<code>"}` with the status below.

Two listeners:

- **Public** (`PUBLIC_ADDR`, default `:8080`): reached only through the Cloudflare tunnel, at
  `PUBLIC_BASE_URL`. The car API, the viewer API and the viewer page.
- **Admin** (`ADMIN_ADDR`, default `:8081`): the owner's LAN only, never routed by the tunnel.
  Pairing codes, cars, shares.

Admin routes do not exist on the public listener, and public routes other than `/healthz` do not
exist on the admin listener.

## Identifiers

| What | Format |
|---|---|
| Car token | 43 chars, base64url (no padding) of 32 random bytes. Shown once at pairing; stored as SHA-256. |
| Share id | 22 chars, base64url of 16 random bytes. |
| Pairing code | 8 chars from `23456789ABCDEFGHJKMNPQRSTVWXYZ`, shown as `XXXX-XXXX`. Accepted with or without the dash, any case. Valid 10 minutes, single use, stored as SHA-256. |

## Both listeners

`GET /healthz` → `200` `ok` (text/plain).

## Car API (public listener)

Every route except `pair` needs `Authorization: Bearer <car token>`; a missing, unknown or revoked
token gets `401 {"error":"unauthorized"}`. Request bodies are limited to 256 KiB (`413
{"error":"too_large"}`); malformed JSON gets `400 {"error":"bad_request"}`.

### `POST /api/v1/car/pair`

```json
{ "code": "ABCD-2345", "carName": "BladeWatch" }
```

`200 {"token": "<car token>"}`. An unknown, expired or already used code gets the same
`400 {"error":"invalid_code"}`. Rate limited per client IP: `429 {"error":"rate_limited"}`.
`carName` is optional (1-64 chars kept; default `Car`).

### `GET /api/v1/car/me`

`200 {"carName": "BladeWatch"}`. Lets the car check that its token still works.

### `POST /api/v1/car/shares`

```json
{ "tripStartedAt": 1796000000000 }
```

`201 {"id": "<share id>", "url": "<PUBLIC_BASE_URL>/s/<share id>"}`. A car has at most one share:
creating one deletes the car's previous share and its points.

### `POST /api/v1/car/shares/{id}/points`

```json
{
  "points": [ { "seq": 1, "tMs": 1796000005000, "lat": 6.12, "lon": 125.17, "speedKmh": 42.0 } ],
  "distanceKm": 12.4,
  "speedKmh": 42.0
}
```

`200 {"lastSeq": 1}`, the highest seq the server holds. Up to 500 points per batch
(`400 {"error":"too_many_points"}`). `seq` increases along the trip; a point with a seq the server
already holds is ignored, so a retried batch is harmless. `lat` in [-90, 90] and `lon` in
[-180, 180] (`400 {"error":"bad_point"}`). `distanceKm` and `speedKmh` (both >= 0) are the trip
distance so far and the current speed. `points` may be empty (the car does not send one while parked, but the server accepts it). Another car's share,
or none, gets `404 {"error":"not_found"}`.

### `DELETE /api/v1/car/shares/{id}`

`204`. Deletes the share and all its points. `404 {"error":"not_found"}` when it is not this car's.

## Viewer API (public listener)

### `GET /api/v1/view/{id}?since=<seq>`

```json
{
  "points": [ { "seq": 1, "tMs": 1796000005000, "lat": 6.12, "lon": 125.17 } ],
  "last": { "tMs": 1796000005000, "lat": 6.12, "lon": 125.17, "speedKmh": 42.0 },
  "distanceKm": 12.4,
  "tripStartedAt": 1796000000000,
  "lastUpdateAt": 1796000006000,
  "serverTime": 1796000007000
}
```

`points` are those with `seq > since` (all when `since` is absent), oldest first, at most the newest
20 000. `last` is null while the share has no point yet. Elapsed time is `serverTime -
tripStartedAt`. An unknown, ended, deleted or expired id always gets the same
`404 {"error":"not_found"}`. Headers: `Cache-Control: no-store`, `X-Robots-Tag: noindex`,
`Referrer-Policy: no-referrer`. Rate limited per client IP: 20 requests per 10 seconds (a page
polls every 10 s), then `429 {"error":"rate_limited"}`. A share past its expiry is a 404 at once, even
before the janitor deletes it.

**Client IP.** Rate limits key on the visitor's address. Behind the tunnel every request comes from
cloudflared, so the server uses the `CF-Connecting-IP` header, but only when the direct peer is a
private or loopback address (the local tunnel daemon); from anything else the header is ignored.

### `GET /s/{id}`

The viewer page (single-page app; any `/s/...` path serves it).

## Admin API (admin listener)

All routes except `login` need the session cookie `bw_admin` (HttpOnly, SameSite=Strict, 12 h);
without it `401 {"error":"unauthorized"}`.

| Route | Body | Response |
|---|---|---|
| `POST /admin/api/login` | `{"password": "..."}` | `204` + cookie; `401 {"error":"bad_password"}`; 5 failures per minute per IP then `429` |
| `POST /admin/api/logout` | | `204` |
| `GET /admin/api/session` | | `204` (logged in) or `401` |
| `POST /admin/api/pairing-codes` | | `201 {"code": "ABCD-2345", "expiresAt": ms}` |
| `GET /admin/api/cars` | | `200 [{"id": 1, "name": "...", "createdAt": ms, "revoked": false}]` |
| `POST /admin/api/cars/{id}/revoke` | | `204`; also deletes the car's share and points |
| `GET /admin/api/shares` | | `200 [{"id": "...", "carName": "...", "createdAt": ms, "lastUpdateAt": ms, "points": n}]` |
| `POST /admin/api/shares/{id}/end` | | `204`; deletes the share and its points |

`GET /admin/` and anything under it serves the admin page.

## Expiry

A share is deleted, with its points, when the car deletes it, when the car is revoked, when it has
had no update for 24 hours, or when it is older than 8 days (a manual trip ends itself after 7).
