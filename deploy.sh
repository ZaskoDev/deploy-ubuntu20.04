#!/bin/bash

# --- INTERAKTYWNE PYTANIA ---
read -p "Podaj nazwę projektu: " PROJECT_NAME
read -p "Podaj domenę (np. example.com): " DOMAIN_NAME
read -p "Podaj wersję PHP (np. 7.4): " PHP_VERSION
read -s -p "Podaj hasło root MySQL: " MYSQL_ROOT_PASSWORD
echo

# --- UPDATE SYSTEMU ---
echo "[INFO] Aktualizacja systemu..."
sudo apt update && sudo apt upgrade -y

# --- INSTALL LAMP STACK ---
echo "[INFO] Instalacja Apache, PHP i modułów..."
sudo apt install -y apache2 mysql-server php$PHP_VERSION php$PHP_VERSION-cli php$PHP_VERSION-mysql php$PHP_VERSION-curl php$PHP_VERSION-gd php$PHP_VERSION-mbstring php$PHP_VERSION-xml php$PHP_VERSION-zip unzip wget curl

# --- INSTALL PHPMYADMIN ---
echo "[INFO] Instalacja phpMyAdmin..."
sudo apt install -y phpmyadmin

# --- KONFIGURACJA MYSQL ---
echo "[INFO] Konfiguracja MySQL..."
sudo mysql -e "ALTER USER 'root'@'localhost' IDENTIFIED WITH mysql_native_password BY '$MYSQL_ROOT_PASSWORD'; FLUSH PRIVILEGES;"

# --- KONFIGURACJA VIRTUALHOST ---
echo "[INFO] Tworzenie katalogu i VirtualHost..."
VHOST_FILE="/etc/apache2/sites-available/$PROJECT_NAME.conf"
sudo mkdir -p /var/www/$PROJECT_NAME
sudo chown -R $USER:$USER /var/www/$PROJECT_NAME

sudo tee $VHOST_FILE > /dev/null <<EOL
<VirtualHost *:80>
    ServerName $DOMAIN_NAME
    DocumentRoot /var/www/$PROJECT_NAME

    <Directory /var/www/$PROJECT_NAME>
        AllowOverride All
        Require all granted
    </Directory>

    ErrorLog \${APACHE_LOG_DIR}/$PROJECT_NAME_error.log
    CustomLog \${APACHE_LOG_DIR}/$PROJECT_NAME_access.log combined
</VirtualHost>
EOL

sudo a2ensite $PROJECT_NAME.conf
sudo a2enmod rewrite
sudo systemctl restart apache2

# --- SSL Z LET'S ENCRYPT ---
echo "[INFO] Instalacja Certbota i konfiguracja SSL..."
sudo apt install -y certbot python3-certbot-apache
sudo certbot --apache -d $DOMAIN_NAME --non-interactive --agree-tos -m twoj-email@example.com

echo "[INFO] Gotowe!"
echo "Twoja strona: https://$DOMAIN_NAME"
echo "Hasło root MySQL: $MYSQL_ROOT_PASSWORD"
