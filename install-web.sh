#!/bin/bash
# Mettre à jour les paquets
apt-get update -y
# Installer Nginx
apt-get install -y nginx
# Démarrer le service Nginx
systemctl start nginx
# Créer notre page web simple
echo "<h1>Bravo ! Mon site est déployé automatiquement via User Data !</h1>" > /var/www/html/index.html