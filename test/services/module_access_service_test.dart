import 'package:flutter_test/flutter_test.dart';
import 'package:parents_responsable/models/app_module.dart';
import 'package:parents_responsable/services/module_access_service.dart';

void main() {
  group('ModuleAccessService.evaluateAccess', () {
    const module = AppModule(
      id: 27,
      nom: 'Détail des notes',
      identifiant: 'details-notes',
      section: 'scolarite',
      type: 'payant',
    );
    const freeModule = AppModule(
      id: 40,
      nom: 'Notes et moyennes',
      identifiant: 'notes-moyennes',
      section: 'scolarite',
      type: 'gratuit',
    );

    test('fail-open avant le premier chargement (ni API ni cache)', () {
      final result = ModuleAccessService.evaluateAccess(
        isLoaded: false,
        modules: const [],
        accessibleModuleIds: const [],
        identifiant: 'details-notes',
      );

      expect(result, isTrue);
    });

    test('fail-open si chargé mais liste de modules vide', () {
      final result = ModuleAccessService.evaluateAccess(
        isLoaded: true,
        modules: const [],
        accessibleModuleIds: const [],
        identifiant: 'details-notes',
      );

      expect(result, isTrue);
    });

    test('module gratuit toujours accessible, même sans abonnement', () {
      final result = ModuleAccessService.evaluateAccess(
        isLoaded: true,
        modules: const [freeModule],
        accessibleModuleIds: const [],
        identifiant: 'notes-moyennes',
      );

      expect(result, isTrue);
    });

    test('module payant ET présent dans accessible_modules → accessible', () {
      final result = ModuleAccessService.evaluateAccess(
        isLoaded: true,
        modules: const [module],
        accessibleModuleIds: const ['details-notes'],
        identifiant: 'details-notes',
      );

      expect(result, isTrue);
    });

    test('module payant NON présent dans accessible_modules → verrouillé', () {
      final result = ModuleAccessService.evaluateAccess(
        isLoaded: true,
        modules: const [module],
        accessibleModuleIds: const [],
        identifiant: 'details-notes',
      );

      expect(result, isFalse);
    });

    test('identifiant inconnu de la liste des modules → accessible (anti-faux-positif)', () {
      final result = ModuleAccessService.evaluateAccess(
        isLoaded: true,
        modules: const [module],
        accessibleModuleIds: const [],
        identifiant: 'identifiant-qui-nexiste-pas',
      );

      expect(result, isTrue);
    });
  });
}
