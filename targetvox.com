# APAGADO el 2026-12-22 por decision del dueno. targetvox.com, www, api y admin.targetvox.com ya no
# llegan a ninguna app: nginx contesta 404 el mismo. La app era commerce-crm (pm2 `commerce-crm`,
# 127.0.0.1:3100), que quedo detenida; su codigo y sus datos siguen en /root/code/commerce-crm.
# Se conservan los bloques y los certificados para que el dominio siga contestando con su propio
# certificado y no caiga en el sitio por defecto de nginx.
# Para volver a encenderlo: revertir este commit en nx-routes (las rutas anteriores estan en el
# commit ae339f0) y, en el droplet, `pm2 start commerce-crm` seguido de `pm2 save`.
server {
    server_name targetvox.com www.targetvox.com api.targetvox.com;

    # APAGADO: ya no se pasa nada a commerce-crm (127.0.0.1:3100).
    location / { return 404; }

    listen 443 ssl; # managed by Certbot
    ssl_certificate /etc/letsencrypt/live/targetvox.com/fullchain.pem; # managed by Certbot
    ssl_certificate_key /etc/letsencrypt/live/targetvox.com/privkey.pem; # managed by Certbot
    include /etc/letsencrypt/options-ssl-nginx.conf; # managed by Certbot
    ssl_dhparam /etc/letsencrypt/ssl-dhparams.pem; # managed by Certbot
    client_max_body_size 12M;
}

server {
    if ($host = www.targetvox.com) { return 301 https://targetvox.com$request_uri; } # managed by Certbot
    if ($host = api.targetvox.com) { return 301 https://$host$request_uri; } # managed by Certbot
    if ($host = targetvox.com)     { return 301 https://$host$request_uri; } # managed by Certbot
    listen 80;
    server_name targetvox.com www.targetvox.com api.targetvox.com;
    return 404; # managed by Certbot
}

# --- admin.targetvox.com: acceso de administración (HTTPS) ---
server {
    server_name admin.targetvox.com;

    # APAGADO: el acceso de administracion tampoco llega a commerce-crm.
    location / { return 404; }

    listen 443 ssl; # managed by Certbot
    ssl_certificate /etc/letsencrypt/live/admin.targetvox.com/fullchain.pem; # managed by Certbot
    ssl_certificate_key /etc/letsencrypt/live/admin.targetvox.com/privkey.pem; # managed by Certbot
    include /etc/letsencrypt/options-ssl-nginx.conf; # managed by Certbot
    ssl_dhparam /etc/letsencrypt/ssl-dhparams.pem; # managed by Certbot
    client_max_body_size 12M;
}

server {
    listen 80;
    server_name admin.targetvox.com;
    return 301 https://$host$request_uri;
}
