# 1. Use the lightweight Nginx image
FROM nginx:alpine

# 2. Remove the default Nginx welcome page
RUN rm /usr/share/nginx/html/index.html

# 3. Copy your custom Nginx config (the one with the /api/ proxy)
# This replaces the need for a ConfigMap for default.conf
COPY default.conf /etc/nginx/conf.d/default.conf

# 4. Copy your index.html into the web server's root folder
COPY index.html /usr/share/nginx/html/index.html

# 5. Nginx runs on port 80 by default
EXPOSE 80