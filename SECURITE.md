# Sécurité — Budget Vocal

Dernière revue : 18 décembre 2026.

## Architecture

Un seul fichier `index.html`. React chargé depuis un CDN (versions figées,
empreintes SRI), compilé dans le navigateur par Babel. **Aucun serveur, aucune
base de données, aucune authentification, aucun paiement, aucun appel à une
IA.** Toutes les données vivent dans le stockage local du téléphone.

## Les 7 portes

| Porte | État | Commentaire |
|---|---|---|
| 1. Ce que le navigateur montre | Fermée par le patch en attente | Données personnelles retirées du code ; scripts CDN figés avec empreintes SRI ; CSP avec `connect-src 'none'` (aucune exfiltration réseau possible). Reste : l'historique Git public contient les anciennes versions — envisager un dépôt privé. |
| 2. La clé d'IA | Sans objet | Aucune clé, aucun appel IA. Si un appel IA est ajouté un jour, il devra passer par un serveur, jamais depuis le navigateur. |
| 3. RLS | Sans objet | Pas de base serveur. Données en clair dans le stockage local : acceptable en usage personnel, à chiffrer si l'appli devient multi-utilisateur. |
| 4. Propriété des données | Sans objet | Pas de comptes ni de routes serveur. L'accès physique à l'appareil déverrouillé donne accès aux données. |
| 5. Espace admin | Sans objet | Aucune page ni action d'administration. |
| 6. Limites à l'inscription | Sans objet | Aucune inscription ni connexion. |
| 7. Webhook de paiement | Sans objet | Aucun paiement. |

## Points de vigilance connus

- La CSP garde `'unsafe-inline'` et `'unsafe-eval'`, nécessaires tant que
  Babel compile le code dans le navigateur. Le jour où le code sera
  pré-compilé, les retirer.
- Ne jamais remettre de données personnelles (adresses e-mail, montants,
  détails familiaux) en dur dans le code : le dépôt est public.
- Les données locales ne sont pas chiffrées et disparaissent si le navigateur
  purge son stockage : exporter une sauvegarde depuis l'onglet Rapports.

## Vérification à relancer

Avant chaque mise en ligne et après chaque grosse modification :

```bash
bash scripts/verifier-securite.sh
```

Le script échoue si une adresse e-mail personnelle, une clé d'API, un appel
réseau ou un script externe sans empreinte SRI réapparaît dans `index.html`.
