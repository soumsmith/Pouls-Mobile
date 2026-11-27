/// Un module/fonctionnalité souscrit par l'ÉTABLISSEMENT pour un élève
/// précis — renvoyé dans `data.modules` par
/// `GET /vie-ecoles/eleve/detail/{matricule}?ecole={code}`.
///
/// À ne pas confondre avec [AppModule] (lib/models/app_module.dart), qui
/// représente les modules souscrits par le PARENT via
/// `/espace-parent/subscriptions/{id}` — deux sources de souscription
/// indépendantes pour une même fonctionnalité (voir `moduleIdentifiant`,
/// commun aux deux, pour les rapprocher).
class EleveModuleEtablissement {
  final int moduleId;
  final String nom;
  final String identifiant;
  final String section;
  final String? description;
  final String type;
  final String? uidService;
  final bool actif;
  final bool autorise;

  const EleveModuleEtablissement({
    required this.moduleId,
    required this.nom,
    required this.identifiant,
    required this.section,
    this.description,
    required this.type,
    this.uidService,
    required this.actif,
    required this.autorise,
  });

  bool get isGratuit => type.toLowerCase() == 'gratuit';
  bool get isPayant => type.toLowerCase() == 'payant';

  /// Déverrouillé pour cet élève : le module est actif côté établissement ET
  /// l'établissement en a autorisé l'usage pour cet élève précis.
  bool get estDeverrouille => actif && autorise;

  factory EleveModuleEtablissement.fromJson(Map<String, dynamic> json) {
    return EleveModuleEtablissement(
      moduleId: json['module_id'] as int? ?? 0,
      nom: json['nom'] as String? ?? '',
      identifiant: json['identifiant'] as String? ?? '',
      section: json['section'] as String? ?? '',
      description: json['description'] as String?,
      type: json['type'] as String? ?? '',
      uidService: json['uid_service'] as String?,
      actif: json['actif'] as bool? ?? false,
      autorise: json['autorise'] as bool? ?? false,
    );
  }

  /// Parse `data.modules` (liste), `[]` si absent ou vide.
  static List<EleveModuleEtablissement> listFromJson(dynamic modules) {
    if (modules is! List) return [];
    return modules
        .whereType<Map>()
        .map((m) => EleveModuleEtablissement.fromJson(m.cast<String, dynamic>()))
        .toList();
  }
}
