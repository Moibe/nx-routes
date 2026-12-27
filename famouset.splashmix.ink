# nx-routes: ruta de famouset.splashmix.ink → app SvelteKit en 127.0.0.1:5300 (pm2).
# El nombre de ESTE archivo debe ser EXACTAMENTE el dominio: famouset.splashmix.ink
#
# Las líneas "# managed by Certbot" ya vienen escritas: este archivo es la versión final.
# Primer deploy del dominio (una vez, en el droplet, con el DNS ya resolviendo):
#   1) cert primero:  certbot certonly --nginx -d famouset.splashmix.ink
#      certonly y NO `certbot --nginx`: ese modo reescribe este archivo en el servidor, y el
#      `git reset --keep` de nx-routes aborta cuando un commit lo vuelva a tocar.
#   2) symlink en sites-enabled + `nginx -t` + reload (comando exacto en la checklist de la skill).
# (Para un dominio apex con www, agrega "www.famouset.splashmix.ink" a server_name + su redirect,
#  y `-d www.famouset.splashmix.ink` al certbot.)

server {
    server_name famouset.splashmix.ink;

    location / {
        proxy_pass http://127.0.0.1:5300;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_set_header X-Forwarded-Host $host;
    }

    listen 443 ssl; # managed by Certbot
    ssl_certificate /etc/letsencrypt/live/famouset.splashmix.ink/fullchain.pem; # managed by Certbot
    ssl_certificate_key /etc/letsencrypt/live/famouset.splashmix.ink/privkey.pem; # managed by Certbot
    include /etc/letsencrypt/options-ssl-nginx.conf; # managed by Certbot
    ssl_dhparam /etc/letsencrypt/ssl-dhparams.pem; # managed by Certbot
    client_max_body_size 12M;
}

server {
    if ($host = famouset.splashmix.ink) { return 301 https://$host$request_uri; } # managed by Certbot
    listen 80;
    server_name famouset.splashmix.ink;
    return 404; # managed by Certbot
}
