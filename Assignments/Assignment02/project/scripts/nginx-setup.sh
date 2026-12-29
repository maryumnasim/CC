#!/bin/bash
set -eux

dnf update -y
dnf install -y nginx openssl

systemctl enable nginx

TOKEN=$(curl -X PUT "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")

PUBLIC_IP=$(curl -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/public-ipv4)

mkdir -p /etc/nginx/ssl

openssl req -x509 -nodes -days 365 \
  -newkey rsa:2048 \
  -keyout /etc/nginx/ssl/nginx.key \
  -out /etc/nginx/ssl/nginx.crt \
  -subj "/CN=$PUBLIC_IP" \
  -addext "subjectAltName=IP:$PUBLIC_IP"

cat > /etc/nginx/conf.d/myapp.conf <<'EOF'
upstream backend_servers {
%{ for ip in backend_ips ~}
    server ${ip}:80 max_fails=3 fail_timeout=30s;
%{ endfor ~}
}

server {
    listen 80;
    server_name _;
    return 301 https://$host$request_uri;
}

server {
    listen 443 ssl;
    server_name _;

    ssl_certificate /etc/nginx/ssl/nginx.crt;
    ssl_certificate_key /etc/nginx/ssl/nginx.key;

    location / {
        proxy_pass http://backend_servers;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_connect_timeout 5s;
        proxy_read_timeout 30s;
    }

    location /health {
        default_type text/plain;
        return 200 "Nginx is healthy\n";
    }

    location /backend-check {
        proxy_pass http://backend_servers/;
    }
}
EOF

nginx -t
systemctl restart nginx
