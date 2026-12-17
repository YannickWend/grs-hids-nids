# Serveur DMZ : Lab WordPress vulnérable

Serveur cible hébergé en DMZ pour les scénarios d'attaque / détection NIDS (Suricata).

## Réseau

| Paramètre        | Valeur              |
|------------------|---------------------|
| Interface        | DMZ (em4 de FRW-A)  |
| Réseau           | 10.1.200.0/24       |
| IP du serveur    | 10.1.200.10         |
| Passerelle       | 10.1.200.254 (FRW-A)|

Configuration IP figée dans `netplan/` (fichier `*.yaml` fourni).

## Système applicatif

Le serveur ne contient **aucune configuration maison** : il exécute, sans modification,
le lab public **wordpress-vulnerable-lab**.

| Élément   | Valeur                                                        |
|-----------|---------------------------------------------------------------|
| Dépôt     | https://github.com/ayinedjimi/wordpress-vulnerable-lab.git    |
| Version   | tag **v2.0.0** (commit `4ee7588`)                             |
| Lancement | `docker compose up -d` (fichier `docker-compose.yml` par défaut) |

## Reproduction

```bash
git clone https://github.com/ayinedjimi/wordpress-vulnerable-lab.git
cd wordpress-vulnerable-lab
git checkout v2.0.0
docker compose up -d
```

## Services et ports exposés

Tous les conteneurs sont préfixés `wpvl-` et écoutent sur `0.0.0.0` (joignables sur `10.1.200.10:<port>`).

| Conteneur       | Image                              | Port hôte | Port interne | Rôle                         |
|-----------------|------------------------------------|-----------|--------------|------------------------------|
| wpvl-wordpress  | wordpress-vulnerable-lab-wordpress | 31338     | 80           | Site WordPress vulnérable    |
| wpvl-pma        | phpmyadmin:5                       | 31339     | 80           | phpMyAdmin                   |
| wpvl-adminer    | adminer:latest                     | 31341     | 8080         | Adminer (gestion BDD)        |
| wpvl-db         | mysql:5.7                          | 31306     | 3306         | Base de données MySQL        |
| wpvl-redis      | redis:6                            | 31379     | 6379         | Cache Redis                  |
| wpvl-memcached  | memcached:1.6                      | 31211     | 11211        | Cache Memcached              |
| wpvl-mailhog    | mailhog/mailhog:latest             | 31325 / 31340 | 1025 / 8025 | SMTP de test / interface web |

Cible principale des attaques : **http://10.1.200.10:31338** (WordPress).

## Note sécurité

Les identifiants (BDD, WordPress admin) sont ceux par défaut du lab public et ne sont
donc pas des secrets du projet — ils sont volontairement faibles puisque c'est une
cible d'entraînement. Aucune donnée réelle n'est présente.
