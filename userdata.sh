#!/bin/bash
set -e

apt-get update -y && apt-get upgrade -y
apt-get install -y curl git gnupg2 ca-certificates lsb-release

# nginx
apt-get install -y nginx
systemctl enable nginx && systemctl start nginx

# node 18 + pm2
curl -fsSL https://deb.nodesource.com/setup_18.x | bash -
apt-get install -y nodejs
npm install -g pm2

# mongodb
curl -fsSL https://www.mongodb.org/static/pgp/server-7.0.asc \
  | gpg --dearmor -o /usr/share/keyrings/mongodb-server-7.0.gpg

echo "deb [ arch=amd64,arm64 signed-by=/usr/share/keyrings/mongodb-server-7.0.gpg ] \
  https://repo.mongodb.org/apt/ubuntu noble/mongodb-org/7.0 multiverse" \
  | tee /etc/apt/sources.list.d/mongodb-org-7.0.list

apt-get update -y && apt-get install -y mongodb-org
systemctl enable mongod && systemctl start mongod

for i in {1..20}; do
  mongosh --eval "db.adminCommand('ping')" --quiet &>/dev/null && break
  sleep 2
done

# clone and start app
APP_DIR="/opt/node_dummy_app"
git clone https://bitbucket.org/divyam-singal/node_dummy_app.git $APP_DIR
cd $APP_DIR && npm install

sudo -u ubuntu pm2 start npm --name "node_dummy_app" -- start
sudo -u ubuntu pm2 save
env PATH=$PATH:/usr/bin pm2 startup systemd -u ubuntu --hp /home/ubuntu

# verify /mongo endpoint
sleep 5
STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:3000/mongo)
echo "GET /mongo → $STATUS"

# nginx reverse proxy
rm -f /etc/nginx/sites-enabled/default

cat > /etc/nginx/sites-available/node_dummy_app <<'EOF'
server {
    listen 80;
    server_name _;

    location / {
        proxy_pass http://127.0.0.1:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_cache_bypass $http_upgrade;
    }
}
EOF

ln -sf /etc/nginx/sites-available/node_dummy_app /etc/nginx/sites-enabled/
nginx -t && systemctl reload nginx