#!/bin/bash
sudo dnf update -y
sudo dnf install -y nginx
sudo systemctl start nginx
sudo systemctl enable nginx

aws s3 cp s3://my-web-app-465/index.html /usr/share/nginx/html/index.html

