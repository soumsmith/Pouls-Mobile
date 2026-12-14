import '../services/country_service.dart';
import 'secrets.dart';

/// Configuration de l'application
///
/// MOCK_MODE : Active le mode mock (données statiques)
/// Quand MOCK_MODE = false, l'application utilisera RemoteApiService
/// pour consommer les vraies API REST (Quarkus)
class AppConfig {
  /// Sélectionne [MockApiService] (qui lit en réalité la base SQLite locale
  /// — malgré son nom, ce n'est pas de la fausse donnée) plutôt que
  /// [RemoteApiService], qui n'est qu'un squelette non implémenté
  /// (`UnimplementedError` sur chaque méthode, voir ce fichier). `true` par
  /// défaut car c'est aujourd'hui le seul chemin fonctionnel ; repasser à
  /// `--dart-define=MOCK_MODE=false` seulement une fois RemoteApiService
  /// réellement implémenté.
  static const bool MOCK_MODE = bool.fromEnvironment(
    'MOCK_MODE',
    defaultValue: true,
  );

  // URL de base de l'API Pouls Scolaire.
  // Par défaut : l'API de production. Pour pointer vers un backend local en
  // développement, lancer avec, par exemple :
  //   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8889/api   (émulateur Android)
  //   flutter run --dart-define=API_BASE_URL=http://localhost:8889/api  (iOS simulator / Chrome / Desktop)
  //   flutter run --dart-define=API_BASE_URL=http://192.168.1.100:8889/api (appareil physique, IP locale)
  static const String API_BASE_URL = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api-pro.pouls-scolaire.net/api',
  );

  /// URL de base pour l'API de consultation (notes/bulletins), voir
  /// API-CONSULTATION-MOBILE.pdf. Authentification par compte de service
  /// unique (PedagogieAuthService), pas de login par parent.
  static const String PEDAGOGIE_API_BASE_URL =
      'https://api-pedagogie.pouls-scolaire.net/api';

  /// Identifiants du compte de service : lus depuis `lib/config/secrets.dart`
  /// (non versionné, modèle dans `secrets.example.dart`), quel que soit le
  /// mode de lancement. Un `--dart-define` du même nom reste prioritaire.
  static const String PEDAGOGIE_AUTH_EMAIL = String.fromEnvironment(
    'PEDAGOGIE_AUTH_EMAIL',
    defaultValue: Secrets.pedagogieAuthEmail,
  );
  static const String PEDAGOGIE_AUTH_PASSWORD = String.fromEnvironment(
    'PEDAGOGIE_AUTH_PASSWORD',
    defaultValue: Secrets.pedagogieAuthPassword,
  );

  /// URL de base pour l'API Vie-Ecoles. Dépend du pays choisi par
  /// l'utilisateur (connexion/inscription, modifiable dans les paramètres)
  /// — voir [CountryService]. La variable d'environnement
  /// VIE_ECOLES_API_BASE_URL reste prioritaire si définie (utile en dev).
  static String get VIE_ECOLES_API_BASE_URL {
    const envVar = String.fromEnvironment('VIE_ECOLES_API_BASE_URL');
    if (envVar.isNotEmpty) {
      return envVar;
    }
    return CountryService.instance.baseUrl;
  }

  // API Africa
  static const String API_AFRICA_URL = 'https://api-africa.vie-ecoles.com/api';

  // TODO: Configurer le timeout des requêtes HTTP
  static const Duration API_TIMEOUT = Duration(seconds: 30);

  // ─── Configuration des Publicités ─────────────────────────────────────────
  static const bool SHOW_ADS = true;
  static const int AD_INTERVAL = 6;

  // ─── Configuration de Vérification de Paiement ───────────────────────────
  static const int PAYMENT_VERIFICATION_INTERVAL_SECONDS = 5;
  static const int PAYMENT_VERIFICATION_MAX_ATTEMPTS =
      14; // 5s × 14 = 70s (1min10)

  // ─── Logs globaux de l'application (API & Actions) ──────────────────────
  /// URL du script PHP en ligne pour la journalisation des actions et appels API.
  /// Modifiez cette URL avec l'adresse finale où vous hébergerez votre script .php.
  static const String APP_LOG_URL =
      'https://br-immobilier.ci/server_scripts/log_child_add.php';

  /// Rétrocompatibilité pour les ajouts d'enfants
  static const String CHILD_ADD_LOG_URL = APP_LOG_URL;
  // ─── External URLs ───────────────────────────────────────────────────────
  static const String TUTEUR_ADOM_URL =
      'https://tuteur-adom.pouls-scolaire.net/';

  // ─── Store URLs pour le Partage ──────────────────────────────────────────
  static const String IOS_STORE_URL =
      'https://apps.apple.com/app/parent-responsable/id6763526336';
  static const String ANDROID_STORE_URL =
      'https://play.google.com/store/apps/details?id=com.groupegain.parents_responsable&hl=fr';

  /// Retourne les URLs des stores pour le partage
  static String get storeUrl {
    return 'Play Store : $ANDROID_STORE_URL\n\nApp Store : $IOS_STORE_URL';
  }
}
