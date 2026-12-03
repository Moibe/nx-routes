server {
    server_name imagen.splashmix.ink;

    # App SvelteKit (pm2 splashmix-dash). Antes era el sitio estático de dist/.
    location / {
        proxy_pass http://127.0.0.1:5100;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_set_header X-Forwarded-Host $host;
    }

    # FaceID sube dos fotos de hasta 10 MB cada una.
    client_max_body_size 25M;

    listen 443 ssl; # managed by Certbot
    ssl_certificate /etc/letsencrypt/live/imagen.splashmix.ink/fullchain.pem; # managed by Certbot
    ssl_certificate_key /etc/letsencrypt/live/imagen.splashmix.ink/privkey.pem; # managed by Certbot
    include /etc/letsencrypt/options-ssl-nginx.conf; # managed by Certbot
    ssl_dhparam /etc/letsencrypt/ssl-dhparams.pem; # managed by Certbot
}

server {
    if ($host = imagen.splashmix.ink) {
        return 301 https://$host$request_uri;
    } # managed by Certbot

    server_name imagen.splashmix.ink;

    listen 80;
    return 404; # managed by Certbot
}
