# parents_responsable

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

-----------------------------------------------------------------------

## Pour que l'application fonctionne sur l'ios

flutter clean
rm -rf ios/Pods
rm -rf ios/Podfile.lock
flutter pub get
cd ios
pod install
cd ..

-----------------------------------------------------------------------

les accès sont :

mail: mous-soum@groupegain.com
mot de passe  _@26SoumGain
lien : https://heracles.o2switch.net:2096/webmaillogout.cgi


=====


Lien : https://play.google.com/console

COMPTE GMAIL POUR PLAYS STORE

Login : devgroupegain@gmail.com
Mot de passe : _@26SoumGain


# =====

COMPTE GMAIL POUR PLAYS STORE

Login : devgroupegain@gmail.com
Mot de passe : _@26SoumGain

COMPTE iCloud
mous-soum@groupegain.com
DevApple@C0mpte!26







=====

https://api2.vie-ecoles.com/api/vie-ecoles/app-versions


{
    "platform":"ios",
    "latest_version": "1.0.9",
    "minimum_version": "1.0.9",
    "force_update": false,
    "store_url": "https://apps.apple.com/app/parent-responsable/id6763526336",
    "changelog": "Corrections et améliorations"
}


{
    "platform":"android",
    "latest_version": "1.0.9",
    "minimum_version": "1.0.9",
    "force_update": false,
    "store_url": "https://play.google.com/store/apps/details?id=com.groupegain.parents_responsable&hl=fr",
    "changelog": "Corrections et améliorations"
}

=====

## TODO — Modules à aligner avec l'API (`/espace-parent/subscriptions/{id}`)

Modules renvoyés par l'API mais sans tuile/écran correspondant dans l'app (voir `_getModuleIdentifiant` dans `lib/screens/child_list_screen.dart`) :

- [ ] **`Absence-classe`** (payant) — actuellement, "Absences" n'est qu'un filtre à l'intérieur de l'onglet "Présence" (déjà protégé par `presence-classe`), pas une fonctionnalité séparée. À décider : laisser tel quel, ou séparer en une tuile/écran dédié protégé par `Absence-classe`.
- [x] **`details-notes`** (payant) — résolu : la sous-section "Détail des notes" (liste des évaluations par matière) dans `NotesScreenJson` est maintenant protégée par `ModuleGuard(moduleIdentifiant: 'details-notes')`, distincte de l'accès à l'écran Notes lui-même (`notes-moyennes`, gratuit).
- [ ] **`programme-cours`** (payant) — aucun écran "Programme des cours" distinct de `progression-cours` (tuile "Progression"), `Devoir-faire-maison-cours-exercices` (devoirs) ou `emplois-temps` (horaires). À construire si le besoin se confirme.


