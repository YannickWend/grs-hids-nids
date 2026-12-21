Configuration Wazuh - serveur wazuh-server (10.1.7.20)
Projet Lab-Multisite-v2 / chapitre 6 (HIDS)

Fichiers (chemins d'origine sur le serveur Wazuh) :

  ossec.conf                -> /var/ossec/etc/ossec.conf
  rules/local_rules.xml     -> /var/ossec/etc/rules/local_rules.xml
  decoders/local_decoder.xml-> /var/ossec/etc/decoders/local_decoder.xml

Remarques :
- local_rules.xml et local_decoder.xml sont les MODELES PAR DEFAUT de Wazuh
  (aucune regle/decodeur personnalise). La detection utilise les regles
  INTEGREES de Wazuh : FIM 554/550/553, force brute SSH 5760 -> 5763, etc.
- FIM : surveillance temps reel de /root/test-fim (voir bloc <syscheck>).
- Journaux d'authentification lus via journald + /var/log/audit/audit.log.
- Aucun secret dans ces fichiers (cle de cluster vide, pas de mot de passe).
- NON inclus volontairement : client.keys, certificats et cles TLS
  (/etc/filebeat/certs/*, etc/sslmanager.*) -> secrets, a ne pas partager.

Pour recharger apres modification : /var/ossec/bin/wazuh-control restart
