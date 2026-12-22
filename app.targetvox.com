# APAGADO el 2026-12-22 por decision del dueno. app.targetvox.com (el Splashmix de pruebas) ya no
# llega a ninguna app ni sirve archivos: nginx contesta 404 el mismo. Antes pasaba a Gradio
# (pm2 `splashmix-dev`, 127.0.0.1:7800), que quedo detenido; servia las paginas de pruebas de
# /var/www/splashmix-login-dev y /var/www/splashmix-buy-dev; y mandaba /precios y /textos a
# python-mariadb (127.0.0.1:8000), que SIGUE encendido porque lo usa app.splashmix.ink.
# Nada de eso se borro. Se conservan el bloque y el certificado para que el dominio siga
# contestando con su propio certificado y no caiga en el sitio por defecto de nginx.
# Para volver a encenderlo: revertir este commit en nx-routes (las rutas anteriores estan en el
# commit ae339f0) y, en el droplet, `pm2 start splashmix-dev` seguido de `pm2 save`.
server {
    server_name app.targetvox.com;

    # APAGADO: ya no se pasa nada a Gradio (127.0.0.1:7800) ni se sirven las paginas de pruebas.
    location / { return 404; }

    listen 443 ssl; # managed by Certbot
    ssl_certificate /etc/letsencrypt/live/app.targetvox.com/fullchain.pem; # managed by Certbot
    ssl_certificate_key /etc/letsencrypt/live/app.targetvox.com/privkey.pem; # managed by Certbot
    include /etc/letsencrypt/options-ssl-nginx.conf; # managed by Certbot
    ssl_dhparam /etc/letsencrypt/ssl-dhparams.pem; # managed by Certbot
    client_max_body_size 10M;

}

server {   

    if ($host = app.targetvox.com) {
        return 301 https://$host$request_uri;
    } # managed by Certbot
    
    server_name app.targetvox.com;
    listen 80;
    return 404; # managed by Certbot

}
