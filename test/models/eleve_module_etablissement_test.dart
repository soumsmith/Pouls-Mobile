import 'package:flutter_test/flutter_test.dart';
import 'package:parents_responsable/models/eleve_module_etablissement.dart';

void main() {
  group('EleveModuleEtablissement.estDeverrouille', () {
    test('actif ET autorisé → déverrouillé', () {
      final module = EleveModuleEtablissement.fromJson({
        'module_id': 1,
        'nom': 'x',
        'identifiant': 'x',
        'section': 'x',
        'type': 'payant',
        'actif': true,
        'autorise': true,
      });

      expect(module.estDeverrouille, isTrue);
    });

    test('actif côté établissement mais pas autorisé pour cet élève → verrouillé', () {
      final module = EleveModuleEtablissement.fromJson({
        'module_id': 1,
        'nom': 'x',
        'identifiant': 'x',
        'section': 'x',
        'type': 'payant',
        'actif': true,
        'autorise': false,
      });

      expect(module.estDeverrouille, isFalse);
    });

    test('autorisé pour l\'élève mais désactivé par l\'établissement → verrouillé', () {
      final module = EleveModuleEtablissement.fromJson({
        'module_id': 1,
        'nom': 'x',
        'identifiant': 'x',
        'section': 'x',
        'type': 'payant',
        'actif': false,
        'autorise': true,
      });

      expect(module.estDeverrouille, isFalse);
    });

    test('champs actif/autorise absents → valeur par défaut false, donc verrouillé', () {
      final module = EleveModuleEtablissement.fromJson({
        'module_id': 1,
        'nom': 'x',
        'identifiant': 'x',
        'section': 'x',
        'type': 'payant',
      });

      expect(module.estDeverrouille, isFalse);
    });
  });

  group('EleveModuleEtablissement.listFromJson', () {
    test('parse une liste de modules valide', () {
      final list = EleveModuleEtablissement.listFromJson([
        {
          'module_id': 1,
          'nom': 'A',
          'identifiant': 'a',
          'section': 'x',
          'type': 'gratuit',
          'actif': true,
          'autorise': true,
        },
        {
          'module_id': 2,
          'nom': 'B',
          'identifiant': 'b',
          'section': 'x',
          'type': 'payant',
          'actif': true,
          'autorise': false,
        },
      ]);

      expect(list, hasLength(2));
      expect(list[0].identifiant, 'a');
      expect(list[1].estDeverrouille, isFalse);
    });

    test('valeur null renvoie une liste vide au lieu de planter', () {
      expect(EleveModuleEtablissement.listFromJson(null), isEmpty);
    });

    test('valeur qui n\'est pas une liste renvoie une liste vide', () {
      expect(EleveModuleEtablissement.listFromJson('inattendu'), isEmpty);
    });

    test('éléments qui ne sont pas des Map sont ignorés plutôt que de planter', () {
      final list = EleveModuleEtablissement.listFromJson([
        'pas une map',
        {
          'module_id': 1,
          'nom': 'A',
          'identifiant': 'a',
          'section': 'x',
          'type': 'gratuit',
          'actif': true,
          'autorise': true,
        },
      ]);

      expect(list, hasLength(1));
    });
  });
}
