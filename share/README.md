# BladeWatch share server

An optional server you run yourself, so you can send someone a link that shows where your car is
during a trip: the current position and the route since you pressed **Start Trip**.

**How it works.** While a manual trip is open, press **Share location** in the in-car app or the
companion. The car uploads its positions to this server, and anyone with the link watches the car on
a map. The link stops working the moment you stop sharing or end the trip, and the server deletes the
positions. Only the trip you share is ever uploaded.

**How it stays yours.** The server runs on your machine and is published through a Cloudflare tunnel
on your own domain. BladeWatch ships no server, no domain and no default: nothing is shared until you
set this up and pair your car with it. The admin page (pairing codes, revoking cars) is reachable only
on your home network.

## What you need

- A machine that is always on, with Docker and Docker Compose (Linux, macOS or Windows).
- A Cloudflare account with a domain on it (the free plan is enough).
- BladeWatch 1.5.0.0 or later on the car, and on the companion if you share from your phone.

## 1. Create the tunnel

In the Cloudflare dashboard, open **Networks > Tunnels**, create a tunnel (type *Cloudflared*), and
copy its token (the long value after `--token` in the Docker command it shows). Then add a **public
hostname** to the tunnel:

- **Subdomain / domain:** the address viewers will open, for example `share.yourdomain.tld`.
- **Service:** `HTTP`, URL `share-server:8080`.

Do not add a hostname for port 8081: that is the admin page and must stay off the internet.

## 2. Configure

```sh
cd share
cp .env.example .env
```

Edit `.env`:

- `PUBLIC_BASE_URL`: `https://` plus the hostname from step 1.
- `ADMIN_PASSWORD`: a password for the admin page, at least 8 characters.
- `ADMIN_BIND`: this machine's LAN IP to open the admin page from other devices at home, or
  `127.0.0.1` to open it only on this machine.
- `TUNNEL_TOKEN`: the token from step 1.

`.env` holds your domain, password and token. Git ignores it; never commit or share it.

## 3. Start

```sh
docker compose up -d --build
docker compose logs -f share-server     # Ctrl-C to stop following
```

Check it: `https://<your hostname>/healthz` answers `ok`, and `http://<ADMIN_BIND>:8081/admin/`
shows the admin login. `https://<your hostname>/admin/` must NOT show it.

## Already running cloudflared?

If the machine already has a `cloudflared` container for other services, you do not need a second
tunnel. Run only the share server, on the same Docker network as that container, and add one route
to the existing tunnel:

```yaml
# compose.yml next to a .env holding PUBLIC_BASE_URL and ADMIN_PASSWORD
services:
  share-server:
    image: bladewatch-share:local        # docker build -t bladewatch-share:local share/
    container_name: bladewatch-share
    restart: unless-stopped
    env_file: .env
    volumes: [bladewatch-share-data:/data]
    ports: ["<LAN IP>:<free port>:8081"]  # the admin page, on your home network only
    networks: [<the cloudflared network>]
networks:
  <the cloudflared network>: {external: true}
volumes:
  bladewatch-share-data: {}
```

Then, in the tunnel's public hostnames, route your share hostname to `http://bladewatch-share:8080`
and make sure its DNS record is a proxied CNAME to `<tunnel id>.cfargotunnel.com`.

## 4. Pair the car

1. Open the admin page, log in, and press **Generate pairing code**.
2. In the in-car app (Settings > Trip Sharing) or the companion (Settings > Trip Sharing), enter the
   server address (`PUBLIC_BASE_URL`) and the code, and press **Pair**. The code works once, for 10
   minutes.

The car now holds its own token for this server. To cut a car off, press **Revoke** next to it on
the admin page.

## Updating

```sh
git pull
docker compose up -d --build
```

The database lives in the `share-data` volume and survives updates.

## Security notes

- A share link is a secret: anyone who has it sees the car's live position until you stop sharing
  or the trip ends. There is nothing else to see without one.
- The server keeps only the positions of shares that are running. A share with no update for 24
  hours, or older than 8 days, is deleted even if the car never says so. A parked car sends nothing,
  so a share left open while the car stands for a day ends too: share again when you drive off.
- Port 8081 (admin) is published only on `ADMIN_BIND`; port 8080 is not published on the host at
  all, only the tunnel reaches it.

The wire contract between the car, the server and the pages is in [API.md](API.md).
