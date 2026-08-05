FROM debian:stable-slim

# Install required packages
RUN apt-get update && \
    apt-get install -y nginx fcgiwrap spawn-fcgi bash curl procps smartmontools supervisor && \
    rm -rf /var/lib/apt/lists/*

# Copy healthcheck script
COPY healthcheck.sh /var/www/html/healthcheck.sh
RUN chmod +x /var/www/html/healthcheck.sh

# Configure nginx
RUN rm /etc/nginx/sites-enabled/default && \
    printf 'server {\n\
        listen 80;\n\
        location / {\n\
            gzip off;\n\
            fastcgi_pass unix:/var/run/fcgiwrap.sock;\n\
            include fastcgi_params;\n\
            fastcgi_param SCRIPT_FILENAME /var/www/html/healthcheck.sh;\n\
        }\n\
    }\n' > /etc/nginx/sites-enabled/health

# Add Supervisor config to manage fcgiwrap and nginx
RUN mkdir -p /etc/supervisor/conf.d
RUN printf '[supervisord]\n\
nodaemon=true\n\
\n\
[program:fcgiwrap]\n\
command=spawn-fcgi -s /var/run/fcgiwrap.sock /usr/sbin/fcgiwrap\n\
autostart=true\n\
autorestart=true\n\
\n\
[program:nginx]\n\
command=nginx -g "daemon off;"\n\
autostart=true\n\
autorestart=true\n' > /etc/supervisor/conf.d/supervisord.conf

# Start supervisor
CMD ["/usr/bin/supervisord", "-c", "/etc/supervisor/conf.d/supervisord.conf"]

