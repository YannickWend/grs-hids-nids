<div align="center">

# 🛡️ Projet GRS — Supervision, QoS et détection d'intrusion (HIDS/NIDS)

**Réseau d'entreprise hiérarchique émulé sous GNS3 : segmentation, routage OSPF, QoS DiffServ, supervision SNMP et détection d'intrusion**

[![CI](https://github.com/<utilisateur>/<depot>/actions/workflows/ci.yml/badge.svg)](https://github.com/<utilisateur>/<depot>/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/<utilisateur>/<depot>?label=release)](https://github.com/<utilisateur>/<depot>/releases)
![GNS3](https://img.shields.io/badge/GNS3-2.2-blue)
![Cisco IOS](https://img.shields.io/badge/Cisco-IOS%20(Dynamips)-1BA0D7)
![pfSense](https://img.shields.io/badge/pfSense-2.7.2-212121)
![Nagios](https://img.shields.io/badge/Nagios-Core%204.4-green)
![Cacti](https://img.shields.io/badge/Cacti-1.2.30-brightgreen)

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
- [Sécurité du dépôt](#-sécurité-du-dépôt)
- [Auteur et encadrement](#-auteur-et-encadrement)

---

## 🎯 Contexte et objectifs

Ce projet est réalisé dans le cadre du module **Gestion de Réseaux et de Services & Cloud Monitoring** (Thème 1 : HIDS/NIDS).
Il consiste à construire, sous GNS3, le réseau du **site 1 (siège)** d'une entreprise, puis à le rendre **sûr, observable et maîtrisé** :

| Axe | Objectif |
|---|---|
| **Réseau** | Architecture hiérarchique accès / distribution / cœur, VLAN, routage inter-VLAN, OSPF, redondance |
| **Qualité de service** | Différenciation du trafic par DiffServ : classification, marquage DSCP, files d'attente, mise en forme |
| **Supervision** | Collecte SNMP, disponibilité et KPI avec Nagios, graphes de trafic avec Cacti, alertes |
| **Sécurité** | Pare-feu pfSense, ACL, administration sécurisée, détection d'intrusion réseau (Suricata) et hôte (Wazuh) |
| **Analyse** | Capture et analyse de trafic (Wireshark, tshark), centralisation des journaux |

En parallèle, le dépôt sert de terrain d'apprentissage pour **Git, GitHub Actions, le versionnement sémantique et les releases**.

---

## 🏗️ Architecture

| Couche | Équipements | Rôle |
|---|---|---|
| Bordure | FRW-A (pfSense) | Pare-feu, NAT, DNS, sortie Internet |
| Routage | A-SW1, R1, R2 | Interconnexion vers le pare-feu, route par défaut, files d'attente QoS |
| Cœur | A-CORE1, A-CORE2 | Commutation rapide de niveau 3, liens routés |
| Distribution | A-DIST1, A-DIST2 | Passerelles des VLAN (SVI), routage inter-VLAN, marquage DSCP |
| Accès | A-ACC1, A-ACC2 | Raccordement des postes et serveurs, trunks 802.1Q |

> Les commutateurs sont des Cisco 3725 équipés du module **NM-16ESW** (Dynamips). Le lien entre les cœurs est un EtherChannel de niveau 2 portant le VLAN de transit 107, l'EtherChannel de niveau 3 n'étant pas supporté par ce module.

---

## 🌐 Plan d'adressage

Bloc du site : **10.1.0.0/16**, découpé en sous-réseaux /24 (VLAN, liens existants) et /30 (liens point à point cœur–distribution).

### VLAN utilisateurs

| VLAN | Nom | Réseau | Passerelle A-DIST1 | Passerelle A-DIST2 |
|---|---|---|---|---|
| 10 | ADMINISTRATION | 10.1.100.0/24 | 10.1.100.252 | 10.1.100.253 |
| 20 | VOIX | 10.1.20.0/24 | 10.1.20.252 | 10.1.20.253 |
| 30 | SERVEURS | 10.1.30.0/24 | 10.1.30.252 | 10.1.30.253 |
| 50 | SUPERVISION | 10.1.50.0/24 | 10.1.50.252 | 10.1.50.253 |
| 99 | MANAGEMENT | 10.1.99.0/24 | 10.1.99.252 | 10.1.99.253 |

### Liens d'infrastructure

| Lien | Réseau | Adresses |
|---|---|---|
| FRW-A em2 ↔ A-SW1 | 10.1.10.0/24 | FRW-A .254 · A-SW1 .1 |
| A-SW1 ↔ R1 | 10.1.3.0/24 | R1 .1 |
| A-SW1 ↔ R2 | 10.1.5.0/24 | R2 .1 · A-SW1 .2 |
| R1 ↔ R2 | 10.1.2.0/24 | — |
| R1 ↔ A-CORE1 | 10.1.1.0/24 | R1 .254 · A-CORE1 .2 |
| R2 ↔ A-CORE2 | 10.1.4.0/24 | R2 .254 · A-CORE2 .2 |
| A-CORE1 ↔ A-CORE2 (Po1, VLAN 107) | 10.1.7.0/30 | .1 · .2 |
| A-CORE1 ↔ A-DIST1 | 10.1.8.0/30 | .1 · .2 |
| A-CORE2 ↔ A-DIST2 | 10.1.9.0/30 | .1 · .2 |
| A-CORE1 ↔ A-DIST2 | 10.1.11.0/30 | .1 · .2 |
| A-CORE2 ↔ A-DIST1 | 10.1.12.0/30 | .1 · .2 |

### Serveurs et postes

| Machine | VLAN | Adresse | Rôle |
|---|---|---|---|
| kali-1 | 50 | 10.1.50.10 | Poste d'administration, génération de trafic (Ostinato), tests |
| Nagios / Cacti | 50 | 10.1.50.20 | Supervision SNMP et graphes |
| A-ACC1 / A-ACC2 | 99 | 10.1.99.11 / .12 | Adresses de gestion des commutateurs d'accès |

📄 Le détail complet (ports, VLAN de transit, états) est dans [`docs/`](docs/).

---

## ⚙️ Fonctionnalités mises en œuvre

### Commutation et routage
- VLAN 10, 20, 30, 50, 99 sur l'accès et la distribution ; trunks 802.1Q ; EtherChannel statique entre les distributions
- Routage inter-VLAN par **SVI** sur A-DIST1 et A-DIST2
- **OSPF** (processus 1, zone 0) sur tous les équipements de niveau 3, interfaces utilisateurs passives
- Route par défaut vers pfSense diffusée dans OSPF (`default-information originate`)
- pfSense : route de retour 10.1.0.0/16, NAT sortant, résolveur DNS autorisé pour le site

### Qualité de service (DiffServ)

| Classe | Critère | DSCP | Traitement sur R1/R2 |
|---|---|---|---|
| VOIX | UDP 16384–32767 (RTP) | EF (46) | File prioritaire, 25 % max |
| SIGNALISATION | UDP/TCP 5060-5061 (SIP) | CS3 (24) | 5 % garantis |
| GESTION | SNMP, syslog, SSH, Wazuh | CS2 (16) | 10 % garantis |
| WEB | TCP 80, 443 | AF21 (18) | 20 % garantis |
| TRANSFERTS | FTP, TFTP | AF11 (10) | 10 % garantis |
| BEST EFFORT | Reste du trafic | 0 | Partage équitable |

- **Classification et marquage** en entrée des SVI de la distribution (ACL étendues + policy-map)
- **Files d'attente** LLQ/CBWFQ en sortie de R1/R2, dans une mise en forme à 2 Mb/s pour créer une congestion contrôlée
- Validation prévue avec **Ostinato** (6 flux simultanés), **iperf3** (gigue, pertes) et **Wireshark** (I/O Graphs par DSCP)

### Supervision
- **SNMPv2c** en lecture seule sur tous les équipements, restreint au VLAN SUPERVISION par ACL
- **Nagios Core** : disponibilité (ping), uptime SNMP, état de 31 liens critiques, CPU des équipements Cisco ; dépendances parent/enfant pour distinguer DOWN et UNREACHABLE
- **Cacti** : graphes de trafic des interfaces et de CPU

---

## 🧰 Technologies

| Domaine | Outils |
|---|---|
| Émulation | GNS3, GNS3 VM, VMware Fusion, Dynamips |
| Équipements | Cisco IOS (c3725 + NM-16ESW), pfSense CE 2.7.2 |
| Systèmes | Kali Linux, Ubuntu Server |
| Supervision | SNMPv2c, Nagios Core 4.4, Cacti 1.2 |
| Trafic et QoS | Ostinato, iperf3, Wireshark, tshark |
| Sécurité (à venir) | Suricata, Wazuh, FreeRADIUS |
| DevOps | Git, GitHub Actions, Conventional Commits, SemVer |

---

## 📁 Structure du dépôt

```text
.
├── topology/              # Projet GNS3 (.gns3) et captures du schéma
├── configs/               # Configurations exportées des équipements
│   ├── routers/           #   R1, R2, A-SW1
│   ├── switches/          #   A-CORE*, A-DIST*, A-ACC*
│   ├── pfsense/           #   Sauvegarde config.xml (secrets retirés)
│   └── servers/           #   Nagios (conf.d), netplan, etc.
├── automation/            # Scripts Ansible et Python (export des configs, tests)
├── docs/                  # Plan d'adressage, rapport, captures, schémas
├── .github/
│   └── workflows/         # CI (validation, lint, secrets) et release
├── .gitignore             # Images IOS/QEMU, disques de VM, captures lourdes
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
git clone https://github.com/<utilisateur>/<depot>.git
cd <depot>
```
1. Ouvrir `topology/*.gns3` dans GNS3 (adapter le chemin des VM VMware si nécessaire).
2. Associer les modèles GNS3 aux images locales (c3725, VM).
3. Démarrer les nœuds ; les configurations de référence sont dans `configs/`.

### Vérifications
| Test | Commande / accès | Résultat attendu |
|---|---|---|
| Voisins OSPF | `show ip ospf neighbor` | Tous en `FULL` |
| Route par défaut | `show ip route` | `O*E2 0.0.0.0/0` |
| Sortie Internet | `ping 1.1.1.1` depuis la Kali | Réponses |
| Supervision | `http://10.1.50.20/nagios4` | Hôtes UP, services OK |
| Graphes | `http://10.1.50.20/cacti` | Courbes de trafic |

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
| Lint Ansible / Python | Garder des scripts propres et cohérents |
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
| **v0.2.0** | QoS DiffServ : classification, marquage, files d'attente, tests Ostinato/iperf3/Wireshark | 🔄 Configuré, tests à faire |
| **v0.3.0** | Supervision : Nagios (KPI, état des liens, CPU), Cacti, alertes e-mail, tests de panne | 🔄 En cours |
| **v0.4.0** | Sécurité : ACL inter-VLAN, SSH, RADIUS, durcissement | ⏳ À faire |
| **v0.5.0** | Détection d'intrusion : Suricata (NIDS), Wazuh (HIDS), centralisation des logs | ⏳ À faire |
| **v1.0.0** | Projet complet : rapport, démo, documentation finale | ⏳ À faire |

---

## 🔐 Sécurité du dépôt

- Aucun mot de passe, communauté SNMP ou clé n'est versionné en clair : les configurations exportées sont **nettoyées** avant commit (valeurs remplacées par des variables).
- Les sauvegardes pfSense (`config.xml`) sont expurgées de leurs secrets.
- La détection de secrets de la CI bloque toute Pull Request qui en contiendrait.

---

## 👤 Auteur et encadrement

| | |
|---|---|
| **Réalisé par** | *Nom de l'étudiant / binôme* |
| **Encadrante** | I. Elloumi |
| **Établissement** | École Nationale d'Ingénieurs de Tunis — Université de Tunis El Manar |
| **Module** | Gestion de Réseaux et de Services & Cloud Monitoring |

<div align="center">

*Projet académique — 2026-2027*

</div>