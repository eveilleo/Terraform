apt-get update
apt-get install -y nginx

echo "<h1>Hello depuis l'instance $(hostname)</h1>" > /var/www/html/index.html

systemctl start nginx
systemctl enable nginx