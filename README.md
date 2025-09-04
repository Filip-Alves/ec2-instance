## Déploiement EC2 automatisé avec AWS CLI & LocalStack

Ce projet simule un déploiement Infrastructure as Code (IaC) d'un serveur web Nginx sur EC2, entièrement piloté par l’AWS CLI dans un environnement **LocalStack**.

### Prérequis

- AWS CLI v2
- Docker

### Lancement rapide

```bash
# Cloner le dépôt
git clone [URL_DE_VOTRE_REPO]
cd [NOM_DU_DOSSIER]

# Rendre le script exécutable
chmod +x script-deploy-ec2.sh

# Lancer le déploiement complet
./script-deploy-ec2.sh
```

### Description

Le script `script-deploy-ec2.sh` automatise la création de toutes les ressources nécessaires :

- Groupe de sécurité (règles HTTP/SSH)
- Paire de clés EC2
- Instance EC2 configurée via un script User Data (`install-web.sh`)

> **Note importante :**
> En raison des limitations réseau de la version gratuite de LocalStack, la validation du succès ne se fait pas via un navigateur web.
> Le script récupère et affiche les logs de la console de l’instance pour prouver que l’automatisation a bien fonctionné.

### Fichiers du projet

```text
script-deploy-ec2.sh   # Script d’orchestration principal
install-web.sh          # Script de configuration du serveur (User Data)
notions-projet.md       # Résumé des concepts AWS et commandes utilisées
```
