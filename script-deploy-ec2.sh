#!/bin/bash
# ==============================================================================
# SCRIPT DE DÉPLOIEMENT D'UN SERVEUR WEB SUR EC2 VIA LOCALSTACK
# ==============================================================================

# --- ÉTAPE 1 : DÉMARRAGE DE L'ENVIRONNEMENT PERSISTANT ---
# Lance un conteneur Docker nommé 'localstack-persistant' qui survivra aux arrêts.
echo "Lancement du conteneur LocalStack..."
docker run --name localstack-persistant -d -p 4566:4566 -p 4510-4559:4510-4559 localstack/localstack

# --- ÉTAPE 2 : CONFIGURATION DE LA SÉCURITÉ ---
echo "Création du groupe de sécurité..."
# Crée un groupe de sécurité et stocke son ID dans une variable.
SG_ID=$(aws ec2 create-security-group --group-name mon-sg-web --description "Groupe pour autoriser SSH et HTTP" --query "GroupId" --output text)
echo "Groupe de sécurité créé avec l'ID : $SG_ID"

echo "Ajout des règles de trafic entrant (Ingress)..."
# Autorise le trafic SSH (port 22) depuis n'importe où.
aws ec2 authorize-security-group-ingress --group-id $SG_ID --protocol tcp --port 22 --cidr 0.0.0.0/0
# Autorise le trafic HTTP (port 80) depuis n'importe où.
aws ec2 authorize-security-group-ingress --group-id $SG_ID --protocol tcp --port 80 --cidr 0.0.0.0/0

echo "Création de la paire de clés EC2..."
# Crée une clé nommée 'my-key' et sauvegarde la clé privée dans un fichier local.
aws ec2 create-key-pair --key-name my-key --query 'KeyMaterial' --output text > my-key.pem
# (Sur Windows, n'oubliez pas de sécuriser ce fichier avec icacls si nécessaire)

# --- ÉTAPE 3 : LANCEMENT DE L'INSTANCE EC2 AVEC SCRIPT DE DÉMARRAGE ---
# Assurez-vous que le script 'install-web.sh' est dans le même dossier.
echo "Lancement de l'instance EC2..."
INSTANCE_ID=$(aws ec2 run-instances \
  --image-id ami-785db401 \
  --instance-type t2.micro \
  --key-name my-key \
  --security-group-ids $SG_ID \
  --user-data file://install-web.sh \
  --query "Instances[0].InstanceId" --output text)
echo "Instance lancée avec l'ID : $INSTANCE_ID"

# Attendre un peu que l'instance démarre et exécute le script...
echo "Attente de 60 secondes pour le démarrage de l'instance..."
sleep 60

# --- ÉTAPE 4 : VALIDATION VIA LES LOGS DE LA CONSOLE ---
echo "Récupération des logs de la console pour validation..."
aws ec2 get-console-output --instance-id $INSTANCE_ID --output text

echo "Script terminé. Vérifiez les logs ci-dessus pour la preuve de l'exécution."

# --- ÉTAPE 5 : NETTOYAGE (À EXÉCUTER MANUELLEMENT) ---
# aws ec2 terminate-instances --instance-ids $INSTANCE_ID
# docker stop localstack-persistant
# docker rm localstack-persistant