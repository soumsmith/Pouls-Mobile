import 'package:flutter/material.dart';
import '../config/app_colors.dart';
import '../services/home_background_service.dart';

/// Motif "feuille posée sur l'en-tête" (même rendu que l'accueil) : l'AppBar
/// reprend le fond de l'écran d'accueil choisi par l'utilisateur (noir ou
/// dégradé bleu/vert/orange, voir [HomeBackgroundService]) et la zone de
/// contenu a ses coins du haut arrondis.
///
/// Tout est piloté depuis ce fichier : [enabled] active/désactive le motif
/// dans toute l'app, [radius] règle l'arrondi partout.
abstract final class RoundedContent {
  /// Interrupteur global : `true` → fond d'accueil dans l'AppBar + coins du
  /// haut du contenu arrondis ; `false` → AppBar et contenu d'origine.
  static const bool enabled = false;

  /// Rayon des coins du haut de la zone de contenu.
  static const double radius = 24;

  /// Hauteur ajoutée sous l'AppBar par la "lèvre" arrondie (0 si désactivé).
  static double get lipHeight => enabled ? radius : 0;

  /// Fond de l'AppBar : identique au fond de l'écran d'accueil.
  static BoxDecoration supportDecoration() =>
      HomeBackgroundService().decoration;

  /// Couleur de la zone de contenu : le fond habituel des écrans.
  static Color contentColor(BuildContext context) =>
      AppColors.screenSurfaceThemed(context);
}

/// Bande de [RoundedContent.radius] de haut placée en `bottom` de l'AppBar :
/// ses encoches transparentes laissent voir le fond de l'AppBar, son centre
/// prend la couleur du contenu — le contenu semble ainsi avoir les coins du
/// haut arrondis, sans rien changer aux écrans eux-mêmes.
class RoundedContentLip extends StatelessWidget implements PreferredSizeWidget {
  const RoundedContentLip({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(RoundedContent.radius);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: RoundedContent.radius,
      decoration: BoxDecoration(
        color: RoundedContent.contentColor(context),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(RoundedContent.radius),
        ),
      ),
    );
  }
}
