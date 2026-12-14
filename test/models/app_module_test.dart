import 'package:flutter_test/flutter_test.dart';
import 'package:parents_responsable/models/app_module.dart';

void main() {
  group('AppModule.fromJson', () {
    test('parse un module payant complet', () {
      final module = AppModule.fromJson({
        'id': 27,
        'nom': 'Détail des notes',
        'identifiant': 'details-notes',
        'section': 'scolarite',
        'description': 'Voir le détail des évaluations',
        'type': 'payant',
      });

      expect(module.id, 27);
      expect(module.identifiant, 'details-notes');
      expect(module.isPayant, isTrue);
      expect(module.isGratuit, isFalse);
    });

    test('type "GRATUIT" en majuscules reste reconnu (insensible à la casse)', () {
      final module = AppModule.fromJson({
        'id': 1,
        'nom': 'x',
        'identifiant': 'x',
        'section': 'x',
        'type': 'GRATUIT',
      });

      expect(module.isGratuit, isTrue);
      expect(module.isPayant, isFalse);
    });

    test('id envoyé en string numérique est quand même parsé', () {
      final module = AppModule.fromJson({
        'id': '42',
        'nom': 'x',
        'identifiant': 'x',
        'section': 'x',
        'type': 'payant',
      });

      expect(module.id, 42);
    });

    test('champs manquants tombent sur des valeurs par défaut sûres', () {
      final module = AppModule.fromJson(<String, dynamic>{});

      expect(module.id, 0);
      expect(module.nom, '');
      expect(module.identifiant, '');
      expect(module.description, isNull);
      expect(module.isGratuit, isTrue); // type par défaut : 'gratuit'
    });
  });
}
