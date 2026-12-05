# imagen.splashmix.ink: el sitio estático de Splashmix (/var/www/splashmix.ink) desde el 2026-12-05.
# Antes era la app de imágenes, que ahora vive en splashmix.ink.
server {
    server_name imagen.splashmix.ink;

    error_page 404 /404.html;

    location = /404.html {
        root /var/www/splashmix.ink;
        internal; # evita el acceso directo
    }

    location /images/ {
        root /var/www/splashmix.ink;
    }

    location / {
        root /var/www/splashmix.ink;
        try_files $uri $uri/ =404;
        index index.html;
    }

    location = /nu_index {
        root /var/www/splashmix.ink;
        index nu_index.html;
    }

    location = /reddit {
        root /var/www/splashmix.ink;
        index reddit.html;
    }

    location = /login {
        return 301 https://app.splashmix.ink/login$is_args$args;
    }

    location = /buy {
        return 301 https://app.splashmix.ink/buy$is_args$args;
    }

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
