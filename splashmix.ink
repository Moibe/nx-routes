# splashmix.ink: la app de imágenes (SvelteKit, pm2 splashmix-dash en 127.0.0.1:5100) desde el 2026-12-05.
# El sitio estático que vivía aquí (/var/www/splashmix.ink) pasó a imagen.splashmix.ink; api. y print.
# lo siguen sirviendo como antes. Los cuatro nombres usan el certificado splashmix.ink-0001.
server {
    server_name splashmix.ink;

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
        # Las imágenes grandes (Face ID con FLUX.3 Klein a 2K) pueden pasar de los 60 s de fábrica.
        proxy_read_timeout 180s;
    }

    # FaceID sube dos fotos de hasta 10 MB cada una.
    client_max_body_size 25M;

    listen 443 ssl; # managed by Certbot
    ssl_certificate /etc/letsencrypt/live/splashmix.ink-0001/fullchain.pem; # managed by Certbot
    ssl_certificate_key /etc/letsencrypt/live/splashmix.ink-0001/privkey.pem; # managed by Certbot
    include /etc/letsencrypt/options-ssl-nginx.conf; # managed by Certbot
    ssl_dhparam /etc/letsencrypt/ssl-dhparams.pem; # managed by Certbot
}

# www.splashmix.ink lleva al dominio raíz.
server {
    server_name www.splashmix.ink;

    return 301 https://splashmix.ink$request_uri;

    listen 443 ssl; # managed by Certbot
    ssl_certificate /etc/letsencrypt/live/splashmix.ink-0001/fullchain.pem; # managed by Certbot
    ssl_certificate_key /etc/letsencrypt/live/splashmix.ink-0001/privkey.pem; # managed by Certbot
    include /etc/letsencrypt/options-ssl-nginx.conf; # managed by Certbot
    ssl_dhparam /etc/letsencrypt/ssl-dhparams.pem; # managed by Certbot
}

# api. y print. siguen con el sitio estático, como antes (print. muestra print.html).
server {
	server_name api.splashmix.ink print.splashmix.ink;

    error_page 404 /404.html;

location = /404.html {
    root /var/www/splashmix.ink; # O donde sea que esté tu 404.html
    internal; # Esto es clave: evita el acceso directo
}

    location /images/ {
        root /var/www/splashmix.ink;
    }

    location / {
	root /var/www/splashmix.ink;

	if ($host = print.splashmix.ink) {
	    rewrite ^/$ /print.html break;
	}

	try_files $uri $uri/ @print;
	index index.html;
    }

    location @print {
	if ($host = print.splashmix.ink) {
	    rewrite ^.*$ /print.html last;
	}
	return 404;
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
    ssl_certificate /etc/letsencrypt/live/splashmix.ink-0001/fullchain.pem; # managed by Certbot
    ssl_certificate_key /etc/letsencrypt/live/splashmix.ink-0001/privkey.pem; # managed by Certbot
    include /etc/letsencrypt/options-ssl-nginx.conf; # managed by Certbot
    ssl_dhparam /etc/letsencrypt/ssl-dhparams.pem; # managed by Certbot

}

server {

    if ($host = api.splashmix.ink) {
        return 301 https://$host$request_uri;
    } # managed by Certbot


    if ($host = www.splashmix.ink) {
        return 301 https://$host$request_uri;
    } # managed by Certbot


    if ($host = splashmix.ink) {
        return 301 https://$host$request_uri;
    } # managed by Certbot

    if ($host = print.splashmix.ink) {
        return 301 https://$host$request_uri;
    } # managed by Certbot

    server_name splashmix.ink www.splashmix.ink api.splashmix.ink print.splashmix.ink;
    listen 80;
    return 404; # managed by Certbot

}
