<div align="center">

# 🛡️ Projet GRS — Supervision, QoS et détection d'intrusion (HIDS/NIDS)

**Réseau d'entreprise multi-sites émulé sous GNS3 : segmentation, routage OSPF, QoS DiffServ, supervision SNMP, VPN IPsec et détection d'intrusion**

[![CI](https://github.com/YannickWend/grs-hids-nids/actions/workflows/ci.yml/badge.svg)](https://github.com/YannickWend/grs-hids-nids/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/YannickWend/grs-hids-nids?label=release)](https://github.com/YannickWend/grs-hids-nids/releases)
![GNS3](https://img.shields.io/badge/GNS3-2.2-blue)
![Cisco IOS](https://img.shields.io/badge/Cisco-IOS%20(Dynamips)-1BA0D7)
![pfSense](https://img.shields.io/badge/pfSense-2.7.2-212121)
![Nagios](https://img.shields.io/badge/Nagios-Core%204.4-green)
![Cacti](https://img.shields.io/badge/Cacti-1.2.30-brightgreen)
![Grafana](https://img.shields.io/badge/Grafana-Prometheus-F46800)
![Suricata](https://img.shields.io/badge/Suricata-NIDS-EF3B2D)

*ENIT — Département TIC — 3ᵉ année Télécommunications — Parcours Infrastructures Convergées & Cloud Computing — A.U. 2026-2027*

</div>

---

## 📑 Sommaire

- [Contexte et objectifs](#-contexte-et-objectifs)
- [Architecture](#-architecture)
- [Plan d'adressage](#-plan-dadressage)
- [Fonctionnalités mises en œuvre](#-fonctionnalités-mises-en-œuvre)
- [Technologies](#-technologies)
- [Structure du dépôt](#-structure-du-dépôt)
- [Démarrage rapide](#-démarrage-rapide)
- [Méthode de travail Git](#-méthode-de-travail-git)
- [CI/CD et releases](#-cicd-et-releases)
- [Feuille de route](#-feuille-de-route)
- [Limites connues](#-limites-connues)
- [Sécurité du dépôt](#-sécurité-du-dépôt)

---

## 🎯 Contexte et objectifs

Ce projet est réalisé dans le cadre du module **Gestion de Réseaux et de Services & Cloud Monitoring** (Thème 1 : HIDS/NIDS).
Il consiste à construire, sous GNS3, le réseau d'une entreprise à **deux sites** (siège et agence) reliés par un opérateur, puis à le rendre **sûr, observable et maîtrisé** :

| Axe | Objectif |
|---|---|
| **Réseau** | Architecture hiérarchique accès / distribution / cœur sur chaque site, VLAN, routage inter-VLAN, OSPF, redondance |
| **Interconnexion** | Liaison des deux sites à travers un opérateur simulé, tunnel **VPN IPsec IKEv2** entre les pare-feu |
| **Qualité de service** | Différenciation du trafic par DiffServ : classification, marquage DSCP, files d'attente, mise en forme |
| **Supervision** | Collecte SNMP, disponibilité et KPI avec Nagios (alertes e-mail), graphes avec Cacti, métriques QoS par classe avec Prometheus et Grafana |
| **Sécurité** | Pare-feu pfSense, DMZ, authentification centralisée RADIUS, ACL, administration sécurisée |
| **Détection d'intrusion** | NIDS Suricata sur le pare-feu, cible vulnérable en DMZ, HIDS Wazuh, centralisation des journaux avec ELK |

En parallèle, le dépôt sert de terrain d'apprentissage pour **Git, GitHub Actions, le versionnement sémantique et les releases**.

---

## 🏗️ Architecture

### Site 1 — Siège (10.1.0.0/16)

| Couche | Équipements | Rôle |
|---|---|---|
| Bordure | FRW-A (pfSense) | Pare-feu, NAT, DNS, DMZ, sortie Internet, VPN IPsec, NIDS Suricata |
| Routage | A-SW1, R1, R2 | Interconnexion vers le pare-feu, route par défaut, files d'attente QoS |
| Cœur | A-CORE1, A-CORE2 | Commutation rapide de niveau 3, liens routés |
| Distribution | A-DIST1, A-DIST2 | Passerelles des VLAN (SVI), routage inter-VLAN, marquage DSCP |
| Accès | A-ACC1, A-ACC2 | Raccordement des postes et serveurs, trunks 802.1Q |
| DMZ | Serveur WordPress (Docker) | Cible des scénarios d'attaque |
| Services | VM de supervision | Nagios, Cacti, Prometheus, Grafana, FreeRADIUS, relais mail |

### Site 2 — Agence (10.2.0.0/16)

Même architecture à trois niveaux que le siège : pare-feu **FRW-B**, routeurs R3/R4, cœurs B-CORE1/2, distributions B-DIST1/2, accès B-ACC1/2.

### Interconnexion des sites

Les pare-feu sont reliés à travers un **opérateur simulé** (OP1, OP2) utilisant des plages de documentation (RFC 5737). Un tunnel **IPsec IKEv2** chiffre le trafic entre `10.1.0.0/16` et `10.2.0.0/16`.

> Les commutateurs sont des Cisco 3725 équipés du module **NM-16ESW** (Dynamips). Le lien entre les cœurs est un EtherChannel de niveau 2 portant le VLAN de transit 107, l'EtherChannel de niveau 3 n'étant pas supporté par ce module.

---

## 🌐 Plan d'adressage

Bloc du siège : **10.1.0.0/16** ; bloc de l'agence : **10.2.0.0/16** (même découpage).

### VLAN du siège

| VLAN | Nom | Réseau | Passerelle A-DIST1 | Passerelle A-DIST2 |
|---|---|---|---|---|
| 10 | ADMINISTRATION | 10.1.100.0/24 | 10.1.100.252 | 10.1.100.253 |
| 20 | VOIX | 10.1.20.0/24 | 10.1.20.252 | 10.1.20.253 |
| 30 | SERVEURS | 10.1.30.0/24 | 10.1.30.252 | 10.1.30.253 |
| 40 | UTILISATEURS | 10.1.40.0/24 | 10.1.40.252 | 10.1.40.253 |
| 50 | SUPERVISION | 10.1.50.0/24 | 10.1.50.252 | 10.1.50.253 |
| 99 | MANAGEMENT | 10.1.99.0/24 | 10.1.99.252 | 10.1.99.253 |

### Liens d'infrastructure du siège

| Lien | Réseau | Adresses |
|---|---|---|
| FRW-A ↔ A-SW1 | 10.1.10.0/24 | FRW-A .254 · A-SW1 .1 |
| FRW-A DMZ (em4) | 10.1.200.0/24 | FRW-A .254 · serveur .10 |
| A-SW1 ↔ R1 | 10.1.3.0/24 | R1 .1 · A-SW1 .2 |
| A-SW1 ↔ R2 | 10.1.5.0/24 | R2 .1 · A-SW1 .2 |
| R1 ↔ R2 | 10.1.2.0/24 | — |
| R1 ↔ A-CORE1 | 10.1.1.0/24 | R1 .254 · A-CORE1 .2 |
| R2 ↔ A-CORE2 | 10.1.4.0/24 | R2 .254 · A-CORE2 .2 |
| A-CORE1 ↔ A-CORE2 (Po1, VLAN 107) | 10.1.7.0/30 | .1 · .2 |
| A-CORE1 ↔ A-DIST1 | 10.1.8.0/30 | .1 · .2 |
| A-CORE2 ↔ A-DIST2 | 10.1.9.0/30 | .1 · .2 |
| A-CORE1 ↔ A-DIST2 | 10.1.11.0/30 | .1 · .2 |
| A-CORE2 ↔ A-DIST1 | 10.1.12.0/30 | .1 · .2 |

### Interconnexion

| Élément | Adresse |
|---|---|
| FRW-A (extrémité VPN) | 203.0.113.1 |
| FRW-B (extrémité VPN) | 203.0.113.5 |
| Réseaux protégés | 10.1.0.0/16 ↔ 10.2.0.0/16 |

### Serveurs et postes

| Machine | VLAN | Adresse | Rôle |
|---|---|---|---|
| Kali | 10 | 10.1.100.10 | Poste d'administration, génération de trafic (Ostinato), attaques de test |
| VM de supervision | 50 | 10.1.50.20 | Nagios, Cacti, Prometheus, Grafana, FreeRADIUS, Postfix |
| Serveur DMZ | DMZ | 10.1.200.10 | Lab WordPress vulnérable (cible NIDS) |
| A-ACC1 / A-ACC2 | 99 | 10.1.99.11 / .12 | Adresses de gestion des commutateurs d'accès |

📄 Le détail complet (ports, VLAN de transit, états) est dans [`docs/`](docs/).

---

## ⚙️ Fonctionnalités mises en œuvre

### Commutation et routage
- VLAN 10, 20, 30, 40, 50, 99 sur l'accès et la distribution ; trunks 802.1Q ; EtherChannel
- Routage inter-VLAN par **SVI** sur les distributions
- **OSPF** (processus 1, zone 0) sur tous les équipements de niveau 3, interfaces utilisateurs passives
- Route par défaut vers pfSense diffusée dans OSPF (`default-information originate`)
- pfSense : route de retour vers le bloc du site, NAT sortant, résolveur DNS

### Interconnexion des sites
- Opérateur simulé entre les deux pare-feu
- **VPN IPsec IKEv2** site à site entre FRW-A et FRW-B, règles de passage sur l'interface IPsec
- Validé de bout en bout (poste VLAN 40 du siège ↔ poste VLAN 40 de l'agence)

### Qualité de service (DiffServ)

| Classe | Critère | DSCP | Traitement sur R1/R2 |
|---|---|---|---|
| VOIX | UDP 16384–32767 (RTP) | EF (46) | File prioritaire (LLQ) |
| SIGNALISATION | UDP/TCP 5060-5061 (SIP) | CS3 (24) | Bande passante garantie |
| GESTION | SNMP, syslog, SSH | CS2 (16) | Bande passante garantie |
| WEB | TCP 80, 443 | AF21 (18) | Bande passante garantie |
| TRANSFERTS | FTP, TFTP | AF11 (10) | Bande passante garantie |
| BEST EFFORT | Reste du trafic | 0 | Partage équitable |

- **Classification et marquage** en entrée des SVI de la distribution (`MARQUAGE-DSCP`)
- **Files d'attente** LLQ/CBWFQ (`FILES-QOS`) imbriquées dans une mise en forme (`LIMITE-2M`) sur R1/R2, pour créer une congestion contrôlée
- **Test réalisé** avec Ostinato (6 flux simultanés) : avec QoS, **0 % de perte** pour la voix, la signalisation, la gestion et le web, les pertes étant absorbées par le best effort et les transferts. Comparaison avec une politique sans QoS (`LIMITE-2M-SANS-QOS`)

### Supervision
- **SNMPv2c** en lecture seule sur les équipements
- **Nagios Core** : disponibilité, uptime, état des liens critiques, CPU ; dépendances parent/enfant (DOWN / UNREACHABLE) ; **alertes e-mail** via Postfix relayé par Gmail
- **Cacti** : graphes de trafic des interfaces et de CPU
- **Prometheus + snmp_exporter** (module `cisco_qos` basé sur la CISCO-CLASS-BASED-QOS-MIB) et **Grafana** : débit, rejets et taux de perte **par classe de service**

### Sécurité et détection
- **DMZ** sur FRW-A hébergeant un lab WordPress vulnérable
- **FreeRADIUS** : authentification AAA centralisée des équipements Cisco, avec repli sur les comptes locaux
- **Suricata** (NIDS) sur les interfaces LAN et WAN de FRW-A : détection des scans de services et des attaques web (nikto)
- **Wazuh** (HIDS) : surveillance d'intégrité des fichiers en temps réel (ajout, modification, suppression) et détection de force brute SSH par corrélation des échecs d'authentification
- **ELK** (Elasticsearch, Logstash, Kibana) : centralisation des journaux de pfSense (syslog UDP 5514, découpage grok), exploration dans Kibana et tableaux de bord Grafana

---

## 🧰 Technologies

| Domaine | Outils |
|---|---|
| Émulation | GNS3, GNS3 VM, VMware Fusion, Dynamips |
| Équipements | Cisco IOS (c3725 + NM-16ESW), pfSense CE 2.7.2 |
| Systèmes | Kali Linux, Ubuntu Server, Docker |
| Supervision | SNMPv2c, Nagios Core 4.4, Cacti 1.2, Prometheus, snmp_exporter, node_exporter, Grafana, Postfix |
| Trafic et QoS | Ostinato, Wireshark, tshark |
| Sécurité | IPsec IKEv2, FreeRADIUS, Suricata, Wazuh |
| Journaux | Elasticsearch, Logstash, Kibana 7.17 (Docker Compose) |
| DevOps | Git, GitHub Actions, Conventional Commits, SemVer |

---

## 📁 Structure du dépôt

```text
.
├── topology/                  # Projet GNS3 (.gns3) et captures du schéma
├── configs/
│   ├── site1/                 # Siège
│   │   ├── routeurs/          #   R1, R2
│   │   ├── commutateurs/      #   A-SW1, A-CORE*, A-DIST*, A-ACC*
│   │   ├── postes/            #   Postes VPCS (voix, utilisateurs)
│   │   ├── parefeu/           #   Sauvegarde config.xml de FRW-A (secrets masqués)
│   │   ├── Serveurs/
│   │   │   ├── Supervision/   #   nagios, prometheus, grafana, freeradius, postfix, sonde, réseau
│   │   │   ├── DMZ/           #   netplan, docker-ps, README du lab
│   │   │   ├── Wazuh/         #   ossec.conf du manager, README
│   │   │   └── ELK/           #   docker-compose, logstash, elasticsearch, kibana
│   │   ├── qos/               #   Scénarios de trafic Ostinato (.ostm)
│   │   └── preuves/           #   Journaux Suricata exportés
│   └── site2/                 # Agence (à venir)
├── docs/                      # Plan d'adressage, rapport, captures, schémas
├── .github/
│   └── workflows/             # CI (validation, secrets) et release
├── .gitignore                 # Images IOS/QEMU, disques de VM, captures lourdes
└── README.md
```

> Les **images IOS/QEMU**, les **disques de VM** et les **captures volumineuses** ne sont pas versionnés (licences et taille). Ils sont exclus par le `.gitignore`.

---

## 🚀 Démarrage rapide

### Prérequis
- GNS3 et GNS3 VM de **même version**
- VMware Workstation/Fusion
- Image Cisco **c3725** (non fournie) pour les routeurs et commutateurs
- VM **pfSense**, **Kali Linux** et **Ubuntu Server** (non fournies)
- 16 Go de RAM recommandés

### Lancement
```bash
git clone https://github.com/YannickWend/grs-hids-nids.git
cd grs-hids-nids
```
1. Ouvrir `topology/*.gns3` dans GNS3 (adapter le chemin des VM VMware si nécessaire).
2. Associer les modèles GNS3 aux images locales (c3725, VM).
3. Démarrer les nœuds ; les configurations de référence sont dans `configs/`.
4. Remplacer les valeurs masquées (`<SNMP_COMMUNITY>`, `<PASSWORD>`, `<PSK>`…) par les vôtres avant de réimporter une configuration.

### Vérifications
| Test | Commande / accès | Résultat attendu |
|---|---|---|
| Voisins OSPF | `show ip ospf neighbor` | Tous en `FULL` |
| Route par défaut | `show ip route` | `O*E2 0.0.0.0/0` |
| Sortie Internet | `ping 1.1.1.1` depuis la Kali | Réponses |
| VPN inter-sites | `ping 10.2.40.11` depuis un poste du siège | Réponses, tunnel actif dans **Status → IPsec** |
| Supervision | `http://10.1.50.20/nagios4` | Hôtes UP, services OK |
| Graphes | `http://10.1.50.20/cacti` | Courbes de trafic |
| Métriques QoS | `http://10.1.50.20:3000` (Grafana) | Débit et pertes par classe |
| Lab DMZ | `http://10.1.200.10:31338` | Site WordPress |

---

## 🌿 Méthode de travail Git

- **`main`** est toujours stable et démontrable.
- Chaque avancement se fait sur une branche **`feature/...`** (ou `fix/...`, `docs/...`), puis passe par une **Pull Request** vérifiée par la CI avant fusion.

```text
main ──●─────────────●──────────────●──── (v0.1.0)  (v0.2.0)
        \           /  \            /
         feature/vlan    feature/qos
```

Les messages de commit suivent **[Conventional Commits](https://www.conventionalcommits.org/fr/)** :

| Préfixe | Usage | Exemple |
|---|---|---|
| `feat:` | Nouvelle fonctionnalité | `feat(qos): marquage DSCP sur les SVI de la distribution` |
| `fix:` | Correction | `fix(ospf): router-id en double sur A-CORE2` |
| `docs:` | Documentation | `docs: mise à jour du plan d'adressage` |
| `ci:` | Workflows GitHub Actions | `ci: validation JSON du fichier .gns3` |
| `chore:` | Maintenance | `chore: mise à jour du .gitignore` |

---

## 🔄 CI/CD et releases

### Intégration continue (à chaque push et Pull Request)
| Vérification | Objectif |
|---|---|
| Validation JSON du `.gns3` | Détecter un projet GNS3 corrompu avant la fusion |
| Détection de secrets | Bloquer les mots de passe et communautés SNMP en clair |
| *(à venir)* Batfish | Valider la logique réseau (routage, ACL) à partir des configs |

### Livraison (releases)
- Chaque étape terminée reçoit un **tag SemVer** (`vMAJEUR.MINEUR.CORRECTIF`).
- Le tag déclenche un workflow qui **archive le projet** (zip) et publie une **GitHub Release** avec ses notes de version.

---

## 🗺️ Feuille de route

| Version | Contenu | État |
|---|---|---|
| **v0.1.0** | Réseau de base : VLAN, trunks, EtherChannel, routage inter-VLAN, OSPF, accès Internet | ✅ Terminé |
| **v0.2.0** | QoS DiffServ : classification, marquage, files d'attente, test avec et sans QoS | ✅ Terminé |
| **v0.3.0** | Supervision : Nagios (KPI, liens, CPU, alertes e-mail), Cacti, Prometheus/Grafana | ✅ Terminé |
| **v0.4.0** | Site 2 et interconnexion : réseau de l'agence, opérateur simulé, VPN IPsec | ✅ Terminé |
| **v0.5.0** | Sécurité : RADIUS sur tous les équipements, SSH, ACL inter-VLAN, durcissement | 🔄 En cours (RADIUS sur R1) |
| **v0.6.0** | Détection d'intrusion : Suricata (NIDS), Wazuh (HIDS), centralisation des logs (ELK) | ✅ Terminé |

---

## ⚠️ Limites connues

- La configuration de Cacti réside dans sa base de données et n'est pas versionnée ; elle est décrite dans la documentation.
- Les configurations du site 2 restent à ajouter au dépôt.

---

## 🔐 Sécurité du dépôt

- Aucun mot de passe, communauté SNMP ou clé n'est versionné en clair : les fichiers sont **nettoyés** avant commit par le script `nettoyer-secrets.py`, qui remplace chaque valeur par un marqueur (`<PASSWORD>`, `<SNMP_COMMUNITY>`, `<RADIUS_SECRET>`, `<PSK>`, `<GMAIL_APP_PASSWORD>`…).
- Les sauvegardes pfSense (`config.xml`) sont expurgées de leurs secrets (PSK IPsec, hash des comptes, communauté SNMP).
- La détection de secrets de la CI bloque toute Pull Request qui en contiendrait.

---

<div align="center">

*Projet académique — 2026-2027*

</div>
