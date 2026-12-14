# Documentation — API de consultation des notes et moyennes

**Base URL** : `https://api-pedagogie.pouls-scolaire.net/api/v1`
**Date** : 2026-11-16
**Portée** : récupérer les notes, moyennes, bulletins et décisions de fin d'année d'un élève — y compris les élèves inscrits dans **deux classes** la même année (cursus franco-arabe : une classe arabe, une classe française).

Cette API est déjà intégrée côté application mobile (Flutter), ce document en extrait le contrat pour permettre une implémentation indépendante sur une autre plateforme (web, autre app mobile, backend tiers...).

---

## 1. Vue d'ensemble

Tout est cloisonné par établissement : chaque appel porte un `schoolId` (référence opaque, UUID) dans son chemin. Un élève est identifié par son `matricule`, **unique seulement au sein de son établissement** — jamais à réutiliser seul sans le `schoolId` associé.

Les notes/moyennes sont organisées en 3 niveaux hiérarchiques, chacun avec sa propre référence opaque à récupérer via l'appel précédent :

```
Établissement (schoolId)
  └─ Année scolaire (anneeRef)
       └─ Période (periodeRef)     — trimestre/semestre
       └─ Classe (classeRef)       — 1 ou 2 par élève et par année
            └─ Bulletin (matières → notes)
```

**Règle d'or : ne jamais composer ni deviner une référence.** `schoolId`, `anneeRef`, `periodeRef`, `classeRef` sont toujours des chaînes opaques reçues d'un appel précédent et repassées telles quelles — jamais construites à la main, jamais réutilisées d'un autre établissement ou d'une autre année.

---

## 2. Authentification

Authentification par **compte de service** (pas de login par élève/parent) :

```http
POST /api/v1/auth/login
Content-Type: application/json

{ "email": "<voir gestionnaire de secrets>", "password": "<voir gestionnaire de secrets>" }
```

Ce compte est celui déjà utilisé par l'application mobile (`AppConfig.PEDAGOGIE_AUTH_EMAIL`/`PEDAGOGIE_AUTH_PASSWORD`, fournis au build via `--dart-define`, voir README.md) — un compte de service unique, commun à toutes les requêtes de l'API de consultation, pas un compte par élève/parent.

**⚠️ Les identifiants réels de ce compte ont été retirés de ce document le
2026-12-14 (ils y étaient en clair). Comme ils ont circulé en clair dans le
code et ce fichier, ce mot de passe doit être considéré comme compromis et
changé par l'équipe backend.**

Réponse :
```json
{ "accessToken": "eyJ...", "expiresIn": 3600 }
```

Toutes les requêtes suivantes portent l'en-tête :
```
Authorization: Bearer <accessToken>
Accept: application/json
```

- Renouveler le jeton **avant expiration** (`expiresIn` secondes, prévoir une marge de sécurité, ex. 30s) ou dès qu'une requête répond `401` — dans ce cas, renouveler le jeton et **retenter une seule fois** la requête d'origine.
- `Accept` doit correspondre au contenu attendu : `application/json` partout, sauf `bulletin.pdf` (`application/pdf`) et la photo d'un élève (`image/jpeg`) — l'API répond `406 Not Acceptable` sinon.

---

## 3. Le cas des élèves à deux classes (franco-arabe)

Un élève peut avoir **deux classes la même année**, dans le **même établissement** (ex. une classe arabe et une classe française). Ce ne sont pas deux étiquettes sur le même dossier : chacune a ses propres matières, son propre effectif, son propre rang, son propre bulletin et sa propre décision de fin d'année. Un élève peut être premier dans l'une et dernier dans l'autre.

**L'API ne choisit jamais à la place de l'appelant.** Le flux correct est toujours en deux temps :

```
① GET  .../eleves/{matricule}/classes?annee=...     →  1 ou 2 classes
                      ↓
          l'utilisateur choisit (ou il n'y a rien à choisir si une seule classe)
                      ↓
② GET  .../eleves/{matricule}/bulletin?...&classe=  →  le bulletin de CETTE classe
```

- La liste de l'appel ① a **toujours 1 ou 2 entrées, jamais 0** : un élève sans inscription fait répondre l'appel en 404 avec son motif.
- **L'ordre de la liste n'a aucun sens.** Ne jamais prendre "la première" — c'est l'erreur n°1 et la plus fréquente (voir §7).
- Le paramètre `classe` (= `classeRef`) de l'appel ② est **facultatif si l'élève n'a qu'une classe**, mais **obligatoire s'il en a deux** — sinon l'API répond `400` avec un message nommant les deux classes et leurs références (voir §6).

---

## 4. Endpoints

### 4.1 Lister les établissements accessibles

```http
GET /consultation/etablissements
```

```json
[
  { "schoolId": "04d82a79-f003-408e-ab41-a75a95b32986", "code": "ET0042", "nom": "Collège Moderne d'Abidjan", "archive": true }
]
```
`archive: true` ne signifie pas que l'établissement est inutilisable : il peut encore porter des inscriptions réelles d'élèves. Ne pas l'exclure par défaut dans une recherche d'élève.

### 4.2 Années scolaires d'un établissement

```http
GET /consultation/etablissements/{schoolId}/annees
```

```json
[
  {
    "ref": "P:ce1ad7de-6f64-447d-b83d-3997c05e3daa",
    "libelle": "2026-2027",
    "debut": 2026,
    "fin": 2027,
    "statut": "OPEN",
    "courante": true,
    "origine": "POULS"
  },
  {
    "ref": "H:601",
    "libelle": "Année 2025 - 2026",
    "debut": 2025,
    "fin": 2025,
    "statut": "DIFFUSE",
    "courante": false,
    "origine": "HERITAGE"
  }
]
```
- `ref` commençant par `P:` → année courante du nouveau système. `ref` commençant par `H:` → année archivée (migrée depuis l'ancien système). Traiter cette différence comme un simple préfixe opaque, jamais la parser.
- Prendre l'entrée avec `"courante": true` par défaut ; à défaut, la première de la liste.
- Les années `H:` n'ont **pas** de fiche élève ni de cahier de textes (voir §7, erreur sur les années archivées) : seuls bulletin/bulletins/decision-fin-annee y fonctionnent.

### 4.3 Classes d'un élève pour une année (appel ①)

```http
GET /consultation/etablissements/{schoolId}/eleves/{matricule}/classes?annee={anneeRef}
```

```json
[
  { "classeRef": "P:8f3a1c2e-...", "libelle": "6ème A", "niveau": "6EME", "effectif": 42 },
  { "classeRef": "P:2d71f9b0-...", "libelle": "Classe arabe", "niveau": "6EME", "effectif": 18 }
]
```
- `effectif` est propre à **cette classe précise** (pas un total toutes classes confondues).
- `niveau` peut être absent sur une année archivée (`H:`).
- **404** si le matricule n'existe pas dans cet établissement, ou n'a aucune inscription pour cette année.

### 4.4 Bulletin d'une période (notes + moyennes) — appel ②

```http
GET /consultation/etablissements/{schoolId}/eleves/{matricule}/bulletin
      ?annee={anneeRef}&periode={periodeRef}[&classe={classeRef}]
```

Réponse :
```json
{
  "matricule": "123456M",
  "nom": "KOFFI", "prenoms": "YVES",
  "anneeLibelle": "2026-2027",
  "periodeRef": "P:fc479e4a-...", "periodeLibelle": "1er trimestre",
  "classeRef": "P:17598610-...", "classe": "5EME 1", "niveau": "5EME",
  "moyenne": 12.83, "rang": 8, "effectifClasse": 14,
  "appreciation": "Assez bien",
  "moyenneAnnuelle": null,
  "decisionFinAnnee": null,
  "statut": "DEFINITIF",
  "matieres": [
    {
      "code": "FR", "libelle": "Français", "coefficient": 1.0,
      "moyenne": 11.9, "moyenneCoefficientee": 11.9, "rang": 6,
      "appreciation": "Passable", "professeur": "Jack Balla",
      "notes": [
        { "date": "2026-09-29", "evaluation": "Devoir de niveau", "type": "DN", "note": 10.5, "sur": 20.0, "sur20": 10.5 },
        { "date": "2026-10-12", "evaluation": "INTERROGATION",    "type": "INT","note": 10.0, "sur": 20.0, "sur20": 10.0 }
      ]
    }
  ]
}
```

Champs à connaître :
| Champ | Signification |
|---|---|
| `statut` | `"DEFINITIF"` ou `"PROVISOIRE"` (moyennes calculées à la demande, encore susceptibles de changer) — **toujours afficher la mention à l'utilisateur**. |
| `decisionFinAnnee` | Chaîne libre saisie par l'établissement (ex. `"Admis"`, `"Admis en classe supérieure"`) — **ne jamais coder de valeur en dur**, afficher la chaîne reçue telle quelle, et n'afficher **rien** (pas de tiret, pas de case vide) si elle est `null`. |
| `moyenneAnnuelle` | Calculée au niveau du **placement de l'année**, pas de l'élève seul — peut différer d'une année à l'autre pour le même élève. |
| `notes[].sur20` | Note déjà ramenée sur 20 par l'API, `note`/`sur` restent le barème réel de l'évaluation (ex. 15/20 pour un devoir noté sur 20 avec un coefficient différent). Utiliser `sur20` pour tout affichage comparatif. |

Codes d'erreur spécifiques :
- **`400`** — élève à deux classes, paramètre `classe` manquant :
  ```json
  { "message": "Cet élève relève de plusieurs classes cette année — 6ème A (P:8f3a…), Classe arabe (P:2d71…). Précisez laquelle avec le paramètre « classe » : chacune a son propre bulletin, et aucune ne peut être choisie à votre place." }
  ```
  Les références y figurent déjà : pas besoin de rappeler l'appel ① pour les récupérer.
- **`400`** — année archivée (`H:`) : la fiche/bulletin "détaillé" n'existe pas sur les années archivées pour certains endpoints (voir §7) ; le message le précise.
- **`404`** — élève introuvable, classe ne correspondant pas à cet élève/cette année, ou `classeRef` d'une autre école/année rejoué ici.

### 4.5 Liste de tous les bulletins d'une année (sans sélection de période)

```http
GET /consultation/etablissements/{schoolId}/eleves/{matricule}/bulletins
      ?annee={anneeRef}[&classe={classeRef}]
```

Renvoie un tableau de bulletins (même structure que §4.4), **un par période ayant réellement des notes**, dans l'ordre des périodes — pas besoin de trier ni dédupliquer. `classe` reste obligatoire si l'élève a deux classes pour cette année (même règle qu'en §4.4).

### 4.6 Décision de fin d'année

```http
GET /consultation/etablissements/{schoolId}/eleves/{matricule}/decision-fin-annee
      ?annee={anneeRef}[&classe={classeRef}]
```

Même structure de réponse que §4.4 (`BulletinConsultation`), avec `moyenneAnnuelle` et `decisionFinAnnee` renseignés. Répond **404** si l'année n'est pas encore close pour cet élève — à traiter comme un état "pas encore disponible", pas une erreur bloquante à afficher en rouge.

### 4.7 Bulletin PDF (impression)

```http
GET /consultation/etablissements/{schoolId}/eleves/{matricule}/bulletin.pdf
      ?annee={anneeRef}&periode={periodeRef}[&classe={classeRef}]
Accept: application/pdf
```

Renvoie directement les octets du PDF (`Content-Type: application/pdf`). **`403`** si l'établissement a désactivé l'impression des bulletins — le message serveur l'indique, à afficher tel quel.

### 4.8 Périodes d'une année (pour peupler un filtre "trimestre")

```http
GET /consultation/etablissements/{schoolId}/annees/{anneeRef}/periodes
```
```json
[ { "ref": "P:fc479e4a-...", "libelle": "1er trimestre" } ]
```

---

## 5. Algorithme recommandé

```
1. GET /consultation/etablissements
   → choisir l'établissement (schoolId) — déjà connu si l'appelant gère déjà
     l'inscription de l'élève, sinon à résoudre par un moyen hors de ce document.

2. GET .../{schoolId}/annees
   → prendre l'année "courante": true (sinon la première de la liste).

3. GET .../{schoolId}/eleves/{matricule}/classes?annee={anneeRef}
   → 0 entrée : impossible (404 levé par l'API elle-même, à traiter en amont).
   → 1 entrée : classeRef = cette entrée. Pas de choix à proposer.
   → 2 entrées : présenter un choix explicite à l'utilisateur (ce n'est PAS
     une erreur) — nommer chaque classe par son libellé et, si utile, son
     effectif. Mémoriser le choix pour l'année en cours (ne pas redemander à
     chaque écran).

4. GET .../{schoolId}/eleves/{matricule}/bulletin
     ?annee={anneeRef}&periode={periodeRef}&classe={classeRef si connu}
   → notes et moyennes de la période choisie pour la classe choisie.

   Variante : GET .../bulletins?annee=...&classe=... pour obtenir toutes les
   périodes d'un coup (ex. vue "historique de l'année").
```

Points d'attention transverses :
- **Le choix de classe se répercute sur TOUS les appels suivants** (bulletin, bulletins, decision-fin-annee, bulletin.pdf) — ne pas le redemander à chaque écran, mais le réutiliser tant que l'année ne change pas.
- **Rejouer le choix de classe sur une autre année est invalide** : `classeRef` est scopé à une année précise. Si l'utilisateur change d'année (ex. consulte une année archivée), relancer l'étape 3 pour cette nouvelle année.
- Un élève avec une seule classe n'a jamais besoin d'une UI de choix — ne pas l'imposer artificiellement.

---

## 6. Codes d'erreur — référence rapide

| Code | Signification | Action recommandée |
|---|---|---|
| `400` | Élève à deux classes, `classe` manquant | Afficher le message serveur (il nomme les deux classes) comme un choix à faire, pas une erreur |
| `400` | Référence malformée, ou endpoint non disponible sur une année archivée | Afficher le message serveur |
| `401` | Jeton absent/expiré | Renouveler le jeton (`POST /auth/login`) et retenter une fois |
| `403` | Impression de bulletin désactivée par l'établissement | Afficher le message serveur, masquer le bouton "Télécharger PDF" pour la suite de la session |
| `404` | Élève introuvable, classe/année ne correspondant pas à cet élève, ou décision de fin d'année pas encore disponible | Traiter comme "donnée absente", pas une panne — sauf si la référence utilisée vient d'un autre établissement/année (voir §7) |
| `406` | En-tête `Accept` incorrect pour cet endpoint | Vérifier `Accept: application/pdf` pour bulletin.pdf, `image/jpeg` pour une photo |

---

## 7. Six erreurs fréquentes à éviter

1. **Prendre "la première" classe de la liste.** L'ordre n'a aucun sens — toujours présenter un choix explicite si la liste a 2 entrées.
2. **Traiter le `400` "deux classes" comme une panne.** C'est un refus utile qui nomme déjà les deux choix et leurs références — à afficher comme un choix, pas une erreur générique.
3. **Garder une `classeRef` d'une autre année.** Elle n'est valide que pour l'année où elle a été obtenue (étape 3 de l'algorithme) — en changeant d'année, la redemander.
4. **Garder le matricule sans le `schoolId`.** Le matricule n'est unique qu'au sein d'un établissement ; le même matricule dans un autre établissement désigne un élève différent sans qu'aucune erreur ne le signale automatiquement (sauf 404 si le matricule n'y existe pas).
5. **Rejouer une référence d'un établissement sur un autre.** `anneeRef`/`classeRef`/`periodeRef` sont propres à un `schoolId` — chaque établissement a sa propre chaîne d'appels complète, du début à la fin.
6. **Construire la fiche élève depuis une liste globale d'élèves plutôt que depuis le bulletin.** Une liste "tous les élèves de l'année" peut faire apparaître un même matricule deux fois (une ligne par classe) — ce n'est pas un doublon à corriger, mais pas non plus la source à utiliser pour afficher des notes : utiliser les endpoints bulletin/bulletins dédiés (§4.4/§4.5).

---

## 8. Checklist d'implémentation

- [ ] Un élève à une seule classe affiche son bulletin sans qu'aucun choix ne soit demandé.
- [ ] Un élève à deux classes fait apparaître un choix explicite (nommé), pas une erreur.
- [ ] Le choix de classe est réutilisé par tous les appels dépendants de la même année (bulletin, bulletins, decision-fin-annee, bulletin.pdf).
- [ ] Omettre `classe` sur un élève à deux classes renvoie bien un `400` dont le message s'affiche à l'utilisateur.
- [ ] Changer d'année relance la résolution de classe pour la nouvelle année (pas de réutilisation d'une `classeRef` d'une autre année).
- [ ] `decisionFinAnnee` nul n'affiche rien (ni tiret, ni case vide) ; une chaîne non nulle s'affiche telle quelle, jamais recodée.
- [ ] Un `401` déclenche un renouvellement de jeton puis une seule retentative automatique, invisible pour l'utilisateur.
- [ ] Les erreurs `400`/`403`/`404` affichent le message renvoyé par le serveur plutôt qu'un message générique.
