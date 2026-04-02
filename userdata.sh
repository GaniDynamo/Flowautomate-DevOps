#!/bin/bash
set -e

# Update and install basics
apt-get update -y && apt-get upgrade -y
apt-get install -y curl git gnupg2 ca-certificates

# Install Nginx
apt-get install -y nginx
systemctl enable nginx
systemctl start nginx

# Install Node.js 18 & PM2
curl -fsSL https://deb.nodesource.com/setup_18.x | bash -
apt-get install -y nodejs
npm install -g pm2

# Install MongoDB 8.0 (Correct version for Ubuntu 24.04)
curl -fsSL https://www.mongodb.org/static/pgp/server-8.0.asc | gpg --dearmor -o /usr/share/keyrings/mongodb-server-8.0.gpg
echo "deb [ arch=amd64,arm64 signed-by=/usr/share/keyrings/mongodb-server-8.0.gpg ] https://repo.mongodb.org/apt/ubuntu noble/mongodb-org/8.0 multiverse" | tee /etc/apt/sources.list.d/mongodb-org-8.0.list
apt-get update -y
apt-get install -y mongodb-org
systemctl enable mongod
systemctl start mongod

# Setup Application Directory
APP_DIR="/opt/node_dummy_app"
mkdir -p $APP_DIR
git clone https://bitbucket.org/divyam-singal/node_dummy_app.git $APP_DIR
cd $APP_DIR
npm install
chown -R ubuntu:ubuntu $APP_DIR

# Start App with correct lowercase environment variables
sudo -u ubuntu mongo_uri="mongodb://127.0.0.1:27017/node_dummy_app" \
mongo_database="node_dummy_app" \
pm2 start server.js --name "node_dummy_app"

sudo -u ubuntu pm2 save
sudo -u ubuntu pm2 startup systemd -u ubuntu --hp /home/ubuntu | bash

# Configure Nginx Reverse Proxy
rm -f /etc/nginx/sites-enabled/default
cat <<EOF > /etc/nginx/sites-available/node_dummy_app
server {
    listen 80;
    server_name _;
    location / {
        proxy_pass http://127.0.0.1:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host \$host;
        proxy_cache_bypass \$http_upgrade;
    }
}
EOF
ln -sf /etc/nginx/sites-available/node_dummy_app /etc/nginx/sites-enabled/
systemctl reload nginx