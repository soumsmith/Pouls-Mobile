import '../models/annee_consultation.dart';
import '../models/classe_consultation.dart';
import '../models/ecole_avec_classes.dart';
import '../models/etablissement_consultation.dart';

/// Sous-ensemble de `ConsultationApiService` utilisé par [EcoleClasseResolver],
/// extrait en interface pour pouvoir tester la logique de résolution
/// école/classe avec un faux service, sans appel réseau.
abstract class ConsultationApiForResolution {
  Future<List<EtablissementConsultation>> getCandidateEtablissementsForCode(
    String code,
  );

  Future<List<EcoleAvecClasses>> getEcolesEtClassesPourMatricule(
    String code,
    String matricule,
  );

  Future<List<AnneeConsultation>> getAnnees(String schoolId);

  Future<List<ClasseConsultation>> getClasses(
    String schoolId,
    String matricule, {
    required String anneeRef,
    bool showNotification,
  });
}

/// Résout, pour un élève donné, les couples (établissement, classe) réels
/// parmi lesquels choisir — logique extraite de `child_list_screen.dart` pour
/// être testée indépendamment de l'écran. Couvre à la fois le cursus
/// franco-arabe (deux classes, même établissement, doc
/// API-CONSULTATION-MOBILE §4.6 bis) et la double inscription (deux
/// établissements distincts, §4).
class EcoleClasseResolver {
  EcoleClasseResolver(this._api);

  final ConsultationApiForResolution _api;

  /// Vérification fraîche (jamais de cache) des couples (école, classe)
  /// réels pour [matricule].
  ///
  /// Coût maîtrisé : si le code vie-ecoles ne correspond qu'à un seul
  /// établissement côté Pouls (cas largement majoritaire), on ne vérifie que
  /// les classes de CET établissement — pas la vérification d'inscription
  /// complète sur tous les candidats, réservée aux codes réellement ambigus
  /// (plusieurs établissements candidats).
  Future<List<EcoleAvecClasses>> fetchOptions({
    required String ecoleCode,
    required String matricule,
    required String fallbackEstablishmentName,
    String? fallbackSchoolId,
    String? persistedSchoolId,
  }) async {
    final candidates = await _api.getCandidateEtablissementsForCode(ecoleCode);

    if (candidates.length > 1) {
      return _api.getEcolesEtClassesPourMatricule(ecoleCode, matricule);
    }

    final schoolId = fallbackSchoolId ?? persistedSchoolId;
    if (schoolId == null) return [];

    final annees = await _api.getAnnees(schoolId);
    if (annees.isEmpty) return [];
    final annee = annees.firstWhere((a) => a.courante, orElse: () => annees.first);

    final classes = await _api.getClasses(
      schoolId,
      matricule,
      anneeRef: annee.ref,
      showNotification: false,
    );
    if (classes.isEmpty) return [];

    final ecole = candidates.isNotEmpty
        ? candidates.first
        : EtablissementConsultation(
            schoolId: schoolId,
            code: '',
            nom: fallbackEstablishmentName,
            archive: false,
          );
    return [EcoleAvecClasses(ecole: ecole, annee: annee, classes: classes)];
  }

  /// Nombre total de couples (école, classe) parmi [options].
  static int countCombinations(List<EcoleAvecClasses> options) =>
      options.fold<int>(0, (sum, o) => sum + o.classes.length);

  /// Y a-t-il plus d'un couple (école, classe) possible — l'utilisateur doit
  /// alors choisir, ce n'est pas à l'app de décider à sa place.
  static bool hasAmbiguity(List<EcoleAvecClasses> options) =>
      countCombinations(options) > 1;
}
