# nx-routes: ruta de intercamb.io → app SvelteKit en 127.0.0.1:5000 (pm2 `intercambio`).
# El nombre de ESTE archivo debe ser EXACTAMENTE el dominio: intercamb.io
# Antes vivía en intercambio.moibe.me, que redirige para acá (ver ese archivo).
#
# Este archivo ya trae las rutas del certificado, así que el orden en el droplet es:
#   1) certbot certonly --nginx -d intercamb.io -d www.intercamb.io
#   2) ln -s /etc/nginx/sites-available/intercamb.io /etc/nginx/sites-enabled/intercamb.io
#   3) nginx -t && systemctl reload nginx

server {
    server_name intercamb.io;

    location / {
        proxy_pass http://127.0.0.1:5000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_set_header X-Forwarded-Host $host;
    }

    listen 443 ssl;
    ssl_certificate /etc/letsencrypt/live/intercamb.io/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/intercamb.io/privkey.pem;
    include /etc/letsencrypt/options-ssl-nginx.conf;
    ssl_dhparam /etc/letsencrypt/ssl-dhparams.pem;
    client_max_body_size 12M;
}

# www → sin www
server {
    server_name www.intercamb.io;
    return 301 https://intercamb.io$request_uri;

    listen 443 ssl;
    ssl_certificate /etc/letsencrypt/live/intercamb.io/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/intercamb.io/privkey.pem;
    include /etc/letsencrypt/options-ssl-nginx.conf;
    ssl_dhparam /etc/letsencrypt/ssl-dhparams.pem;
}

server {
    listen 80;
    server_name intercamb.io www.intercamb.io;
    return 301 https://intercamb.io$request_uri;
}
