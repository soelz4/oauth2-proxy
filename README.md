# BEHSA OAuth2 Proxy Authentication Server with NGINX Reverse Proxy

This repository contains a ready-to-deploy OAuth2 Proxy authentication server setup using **NGINX** as a reverse proxy and **Docker Compose** for service orchestration. It is used internally at **BEHSA** for authentication and secure routing of internal services.

![ScreenShot](./screenshot.jpg "ScreenShot")

## 📁 Folder Structure

```text
.
├── oauth2-proxy
│   ├── assets
│   │   ├── css
│   │   │   └── styles.css
│   │   ├── icon
│   │   │   └── robot.png
│   │   ├── img
│   │   │   └── bg.jpg
│   │   └── logo
│   │       └── behsa-logo.png
│   ├── error.html
│   ├── nginx
│   │   ├── certs
│   │   │   ├── private.key
│   │   │   └── public.crt
│   │   └── conf.d
│   │       └── default.conf
│   └── sign_in.html
├── podman-compose.yml
├── README.md
├── screenshot.png
└── setup.sh
```

## ✅ Prerequisites

- [Docker](https://www.docker.com/) & [Docker Compose](https://docs.docker.com/compose/)
- [NGINX Docker Image](https://hub.docker.com/_/nginx)
- [OAuth2 Proxy Docker Image](https://quay.io/repository/oauth2-proxy/oauth2-proxy)

## ⚙️ Configuration and Files

### 1 - HTML and CSS Files

You can customize the OAuth2 Proxy UI using the following files:

- `sign_in.html`: Sign-in page
- `error.html`: Error page

For styling, edit the `styles.css` file located in `oauth2-proxy/static/css/`.

### 2 - Images

- Background image is stored in `oauth2-proxy/static/img/bg.jpg`
- Logo image is located in `oauth2-proxy/static/logo/behsa-logo.png`

### 3 - NGINX Configuration

The NGINX configuration file is located at:  
`oauth2-proxy/nginx/conf.d/default.conf`

Make sure to update the proxy settings if you change port mappings or upstream services.

```conf
server {
    listen 443 ssl;
    server_name <your_server_ip>/<your_server_domain>;

    ssl_certificate /etc/nginx/certs/public.crt;
    ssl_certificate_key /etc/nginx/certs/private.key;

    location / {
        proxy_pass http://oauth2-proxy:4180;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Scheme $scheme;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    # timeout
    proxy_connect_timeout 7200s;
    proxy_send_timeout    7200s;
    proxy_read_timeout    7200s;
    send_timeout          7200s;

    location /assets/ {
        root /usr/share/nginx/html/;
        autoindex off;
    }
}

server {
    listen 80;
    server_name <your_server_ip>/<your_server_domain>;
    return 301 https://$host$request_uri;
}
```

### 4 - Docker Compose Configuration

```yaml
services:
  oauth2-proxy:
    image: art.behsacorp.com/docker/oauth2-proxy:v7.9.0-alpine
    container_name: oauth2-proxy
    volumes:
      - /opt/oauth2-proxy:/custom-ui:Z
      - /etc/ssl/certs/keycloak-ca.crt:/etc/ssl/certs/keycloak-ca.crt:ro
    environment:
      - OAUTH2_PROXY_PROVIDER=keycloak-oidc
      - OAUTH2_PROXY_CLIENT_ID=${OAUTH2_PROXY_CLIENT_ID}
      - OAUTH2_PROXY_HTTP_ADDRESS=0.0.0.0:4180
      - OAUTH2_PROXY_CLIENT_SECRET=${OAUTH2_PROXY_CLIENT_SECRET}
      - OAUTH2_PROXY_COOKIE_SECRET=${OAUTH2_PROXY_COOKIE_SECRET}
      - OAUTH2_PROXY_REDIRECT_URL=https://devsecops.behsacorp.com/oauth2/callback
      - OAUTH2_PROXY_CUSTOM_SIGN_IN_LOGO=/custom-ui/assets/logo/behsa-logo.png
      - OAUTH2_PROXY_EMAIL_DOMAINS=*
      - OAUTH2_PROXY_OIDC_ISSUER_URL=https://auth.behsacorp.com/realms/master
      - SSL_CERT_FILE=/etc/ssl/certs/keycloak-ca2.crt
      - OAUTH2_PROXY_UPSTREAMS=http://172.18.119.100:5000
      - OAUTH2_PROXY_UPSTREAM_TIMEOUT=7200s
      - OAUTH2_PROXY_CUSTOM_TEMPLATES_DIR=/custom-ui
      - OAUTH2_PROXY_COOKIE_SECURE=false
      - OAUTH2_PROXY_OIDC_EMAIL_VERIFIED=false
      - OAUTH2_PROXY_SKIP_EMAIL_VERIFICATION=true
    restart: unless-stopped
  nginx:
    image: art.behsacorp.com/docker/nginx:alpine3.22
    container_name: nginx
    ports:
      - "443:443"
      - "80:80"
    volumes:
      - /opt/oauth2-proxy/assets:/usr/share/nginx/html/assets:ro,Z
      - /opt/oauth2-proxy/nginx/conf.d:/etc/nginx/conf.d:ro
      - /opt/oauth2-proxy/nginx/certs:/etc/nginx/certs:ro
    restart: unless-stopped
```

> 🔐 Replace sensitive values like `client-id`, `client-secret`, and `cookie-secret` with your actual production secrets.

## 🚀 Running the Stack

clone the Repo

```bash
git clone https://github.com/soelz4/oauth2-proxy.git
```

```bash
cd powerdns-dockerized
```

```bash
vim .env
```

make `.env` file

```.env
# ----- OAUTH2-PROXY -----
OAUTH2_PROXY_CLIENT_ID=<client_id>
OAUTH2_PROXY_CLIENT_SECRET=<client_secret>
OAUTH2_PROXY_COOKIE_SECRET=<cookie_secret>
```

inside the `oauth2-proxy-behsa` directory, run the following command:

run `docker-compose.yml` manually after editing variables:

```bash
docker compose -f docker-compose.yml up -d
```

This will start both the OAuth2 Proxy and the NGINX services in detached mode.

## 📌 Notes

- Be sure your Docker volume paths (e.g., `/opt/oauth2-proxy-behsa/`) exist on the host machine.
- Adjust `redirect-url`, `upstream`, and other parameters in the `command` section to suit your environment.

<p align="center">
  <picture>
    <source srcset="https://raw.githubusercontent.com/nordtheme/assets/main/static/images/elements/separators/iceberg/footer/dark/spaced.svg" width="100%" media="(prefers-color-scheme: light), (prefers-color-scheme: no-preference)" />
    <source srcset="https://raw.githubusercontent.com/nordtheme/assets/main/static/images/elements/separators/iceberg/footer/light/spaced.svg" width="100%" media="(prefers-color-scheme: dark)" />
    <img src="https://raw.githubusercontent.com/nordtheme/assets/main/static/images/elements/separators/iceberg/footer/dark/spaced.svg" width="100%" />
  </picture>
</p>
