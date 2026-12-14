import 'package:flutter_test/flutter_test.dart';
import 'package:parents_responsable/models/annee_consultation.dart';
import 'package:parents_responsable/models/classe_consultation.dart';
import 'package:parents_responsable/models/ecole_avec_classes.dart';
import 'package:parents_responsable/models/etablissement_consultation.dart';
import 'package:parents_responsable/services/ecole_classe_resolver.dart';

/// Faux service de consultation, sans appel réseau : permet de tester la
/// logique de désambiguïsation école/classe (franco-arabe, double
/// inscription) indépendamment de `child_list_screen.dart`.
class _FakeConsultationApi implements ConsultationApiForResolution {
  _FakeConsultationApi({
    this.candidates = const [],
    this.enrollments = const [],
    this.annees = const [],
    this.classes = const [],
  });

  final List<EtablissementConsultation> candidates;
  final List<EcoleAvecClasses> enrollments;
  final List<AnneeConsultation> annees;
  final List<ClasseConsultation> classes;

  int getAnneesCallCount = 0;
  int getClassesCallCount = 0;
  int getEcolesEtClassesPourMatriculeCallCount = 0;

  @override
  Future<List<EtablissementConsultation>> getCandidateEtablissementsForCode(
    String code,
  ) async => candidates;

  @override
  Future<List<EcoleAvecClasses>> getEcolesEtClassesPourMatricule(
    String code,
    String matricule,
  ) async {
    getEcolesEtClassesPourMatriculeCallCount++;
    return enrollments;
  }

  @override
  Future<List<AnneeConsultation>> getAnnees(String schoolId) async {
    getAnneesCallCount++;
    return annees;
  }

  @override
  Future<List<ClasseConsultation>> getClasses(
    String schoolId,
    String matricule, {
    required String anneeRef,
    bool showNotification = true,
  }) async {
    getClassesCallCount++;
    return classes;
  }
}

AnneeConsultation _annee(String ref, {bool courante = true}) => AnneeConsultation(
  ref: ref,
  libelle: ref,
  debut: 2026,
  fin: 2027,
  statut: 'ouverte',
  courante: courante,
  origine: 'test',
);

ClasseConsultation _classe(String ref) => ClasseConsultation(classeRef: ref, libelle: ref);

EtablissementConsultation _ecole(String schoolId) =>
    EtablissementConsultation(schoolId: schoolId, code: 'code', nom: 'École $schoolId', archive: false);

void main() {
  group('EcoleClasseResolver.fetchOptions — un seul établissement candidat', () {
    test('une seule classe → un seul couple (école, classe)', () async {
      final api = _FakeConsultationApi(
        candidates: [_ecole('school-1')],
        annees: [_annee('annee-1')],
        classes: [_classe('classe-1')],
      );
      final resolver = EcoleClasseResolver(api);

      final options = await resolver.fetchOptions(
        ecoleCode: 'code',
        matricule: 'mat-1',
        fallbackSchoolId: 'school-1',
        fallbackEstablishmentName: 'Fallback',
      );

      expect(options, hasLength(1));
      expect(options.single.classes, hasLength(1));
      expect(EcoleClasseResolver.countCombinations(options), 1);
      expect(EcoleClasseResolver.hasAmbiguity(options), isFalse);
      // Un seul candidat : pas besoin de la vérification complète multi-établissements.
      expect(api.getEcolesEtClassesPourMatriculeCallCount, 0);
    });

    test('deux classes (cursus franco-arabe) → ambiguïté détectée', () async {
      final api = _FakeConsultationApi(
        candidates: [_ecole('school-1')],
        annees: [_annee('annee-1')],
        classes: [_classe('classe-fr'), _classe('classe-ar')],
      );
      final resolver = EcoleClasseResolver(api);

      final options = await resolver.fetchOptions(
        ecoleCode: 'code',
        matricule: 'mat-1',
        fallbackSchoolId: 'school-1',
        fallbackEstablishmentName: 'Fallback',
      );

      expect(EcoleClasseResolver.countCombinations(options), 2);
      expect(EcoleClasseResolver.hasAmbiguity(options), isTrue);
    });

    test('aucune année disponible → liste vide, pas d\'appel getClasses', () async {
      final api = _FakeConsultationApi(candidates: [_ecole('school-1')], annees: []);
      final resolver = EcoleClasseResolver(api);

      final options = await resolver.fetchOptions(
        ecoleCode: 'code',
        matricule: 'mat-1',
        fallbackEstablishmentName: 'Fallback',
      );

      expect(options, isEmpty);
      expect(api.getClassesCallCount, 0);
    });

    test('aucune classe trouvée pour ce matricule → liste vide', () async {
      final api = _FakeConsultationApi(
        candidates: [_ecole('school-1')],
        annees: [_annee('annee-1')],
        classes: [],
      );
      final resolver = EcoleClasseResolver(api);

      final options = await resolver.fetchOptions(
        ecoleCode: 'code',
        matricule: 'mat-1',
        fallbackEstablishmentName: 'Fallback',
      );

      expect(options, isEmpty);
    });

    test('choisit l\'année "courante", même si elle n\'est pas la première de la liste', () async {
      final api = _FakeConsultationApi(
        candidates: [_ecole('school-1')],
        annees: [_annee('annee-archivee', courante: false), _annee('annee-courante', courante: true)],
        classes: [_classe('classe-1')],
      );
      final resolver = EcoleClasseResolver(api);

      final options = await resolver.fetchOptions(
        ecoleCode: 'code',
        matricule: 'mat-1',
        fallbackSchoolId: 'school-1',
        fallbackEstablishmentName: 'Fallback',
      );

      expect(options.single.annee.ref, 'annee-courante');
    });

    test('aucun schoolId disponible (ni fallback ni persisté) → liste vide, pas d\'appel réseau', () async {
      final api = _FakeConsultationApi(candidates: [_ecole('school-1')], annees: [_annee('a')]);
      final resolver = EcoleClasseResolver(api);

      final options = await resolver.fetchOptions(
        ecoleCode: 'code',
        matricule: 'mat-1',
        fallbackEstablishmentName: 'Fallback',
        // Ni fallbackSchoolId, ni persistedSchoolId fournis : le candidat
        // retourné par le faux service n'a pas vocation à fournir le
        // schoolId utilisé par la résolution (il vient de l'appelant).
      );

      expect(options, isEmpty);
      expect(api.getAnneesCallCount, 0);
    });

    test('aucun candidat mais un schoolId de secours → utilise le nom de secours', () async {
      final api = _FakeConsultationApi(
        candidates: [],
        annees: [_annee('annee-1')],
        classes: [_classe('classe-1')],
      );
      final resolver = EcoleClasseResolver(api);

      final options = await resolver.fetchOptions(
        ecoleCode: 'code',
        matricule: 'mat-1',
        fallbackSchoolId: 'school-de-secours',
        fallbackEstablishmentName: 'Nom de secours',
      );

      expect(options, hasLength(1));
      expect(options.single.ecole.schoolId, 'school-de-secours');
      expect(options.single.ecole.nom, 'Nom de secours');
    });
  });

  group('EcoleClasseResolver.fetchOptions — plusieurs établissements candidats', () {
    test('délègue à getEcolesEtClassesPourMatricule (double inscription)', () async {
      final doubleInscription = [
        EcoleAvecClasses(ecole: _ecole('school-1'), annee: _annee('a1'), classes: [_classe('c1')]),
        EcoleAvecClasses(ecole: _ecole('school-2'), annee: _annee('a2'), classes: [_classe('c2')]),
      ];
      final api = _FakeConsultationApi(
        candidates: [_ecole('school-1'), _ecole('school-2')],
        enrollments: doubleInscription,
      );
      final resolver = EcoleClasseResolver(api);

      final options = await resolver.fetchOptions(
        ecoleCode: 'code',
        matricule: 'mat-1',
        fallbackEstablishmentName: 'Fallback',
      );

      expect(options, same(doubleInscription));
      expect(EcoleClasseResolver.hasAmbiguity(options), isTrue);
      expect(api.getEcolesEtClassesPourMatriculeCallCount, 1);
      // Vérification complète multi-établissements : pas le chemin
      // "un seul candidat" (getAnnees/getClasses directement).
      expect(api.getAnneesCallCount, 0);
      expect(api.getClassesCallCount, 0);
    });
  });
}
