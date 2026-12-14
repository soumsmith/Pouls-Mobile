import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:parents_responsable/config/app_dimensions.dart';
import 'package:parents_responsable/services/home_background_service.dart';
import 'package:parents_responsable/widgets/rounded_content.dart';
import 'package:parents_responsable/config/app_colors.dart';
import 'package:parents_responsable/widgets/main_screen_wrapper.dart';
import 'package:parents_responsable/services/text_size_service.dart';

/// Widget SliverAppBar réutilisable avec personnalisation des actions
class CustomSliverAppBar extends StatelessWidget {
  final String title;
  final Widget? titleWidget;
  final bool isDark;
  final List<Widget>? actions;
  final VoidCallback? onBackTap;
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final Color? backgroundColor;
  final Color? surfaceTintColor;
  final double? expandedHeight;
  final bool floating;
  final bool pinned;
  final double? elevation;
  final TextStyle? titleTextStyle;
  final Widget? flexibleSpace;
  final bool stretch;
  final bool isSliver; // Permet de choisir entre SliverAppBar et AppBar normal
  final Color textColor;
  final Color? actionButtonBackgroundColor;

  /// Fond de l'écran d'accueil + contenu aux coins arrondis (voir
  /// [RoundedContent]). Non renseigné : suit [RoundedContent.enabled].
  /// Sans effet si l'écran impose déjà [backgroundColor] ou [flexibleSpace].
  final bool? useHomeBackground;

  const CustomSliverAppBar({
    super.key,
    required this.title,
    this.titleWidget,
    this.isDark = false, // Gardé pour compatibilité mais ne sera plus utilisé
    this.actions,
    this.onBackTap,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.backgroundColor,
    this.surfaceTintColor,
    this.expandedHeight = 0,
    this.floating = false,
    this.pinned = true,
    this.elevation = 0,
    this.titleTextStyle,
    this.flexibleSpace,
    this.stretch = false,
    this.isSliver = true, // Par défaut, se comporte comme un SliverAppBar
    this.textColor = Colors.black,
    this.actionButtonBackgroundColor,
    this.useHomeBackground,
  });

  @override
  Widget build(BuildContext context) {
    final homeStyle =
        (useHomeBackground ?? RoundedContent.enabled) &&
        backgroundColor == null &&
        flexibleSpace == null;
    if (!homeStyle) return _buildBar(context, homeStyle: false);
    // Se met à jour si l'utilisateur change le fond d'accueil.
    return ListenableBuilder(
      listenable: HomeBackgroundService(),
      builder: (context, _) => _buildBar(context, homeStyle: true),
    );
  }

  Widget _buildBar(BuildContext context, {required bool homeStyle}) {
    final textSizeService = TextSizeService();

    final resolvedTitle =
        titleWidget ??
        (title.isEmpty
            ? null
            : Text(
                title,
                style: homeStyle
                    ? (titleTextStyle ??
                              TextStyle(
                                fontSize: textSizeService.getScaledFontSize(18),
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.5,
                              ))
                          .copyWith(color: Colors.white)
                    : titleTextStyle ??
                          TextStyle(
                            fontSize: textSizeService.getScaledFontSize(18),
                            fontWeight: FontWeight.w700,
                            color: backgroundColor != null
                                ? textColor
                                : AppColors.screenTextPrimaryThemed(context),
                            letterSpacing: -0.5,
                          ),
              ));

    final resolvedLeading =
        leading ??
        (automaticallyImplyLeading
            ? _buildDefaultLeading(context, homeStyle: homeStyle)
            : null);
    final resolvedBgColor = homeStyle
        ? HomeBackgroundService().seamColor
        : backgroundColor ?? AppColors.screenSurfaceThemed(context);
    final resolvedSurfaceColor = surfaceTintColor ?? Colors.transparent;
    final resolvedFlexibleSpace = homeStyle
        ? DecoratedBox(decoration: RoundedContent.supportDecoration())
        : flexibleSpace;
    final PreferredSizeWidget? resolvedBottom = homeStyle
        ? const RoundedContentLip()
        : null;
    final SystemUiOverlayStyle? overlayStyle = homeStyle
        ? SystemUiOverlayStyle.light
        : null;
    final IconThemeData? iconTheme = homeStyle
        ? const IconThemeData(color: Colors.white)
        : null;

    final List<Widget>? resolvedActions = actions != null && actions!.isNotEmpty
        ? [
            ...actions!,
            const SizedBox(
              width: 8,
            ), // Évite que les boutons collent trop au bord droit de l'écran
          ]
        : actions;

    if (!isSliver) {
      return AppBar(
        elevation: elevation ?? 0,
        surfaceTintColor: resolvedSurfaceColor,
        backgroundColor: resolvedBgColor,
        leading: resolvedLeading,
        title: resolvedTitle,
        actions: resolvedActions,
        flexibleSpace: resolvedFlexibleSpace,
        bottom: resolvedBottom,
        systemOverlayStyle: overlayStyle,
        iconTheme: iconTheme,
        centerTitle: false,
      );
    }

    return SliverAppBar(
      expandedHeight: expandedHeight,
      floating: floating,
      pinned: pinned,
      stretch: stretch,
      elevation: elevation ?? 0,
      surfaceTintColor: resolvedSurfaceColor,
      backgroundColor: resolvedBgColor,
      leading: resolvedLeading,
      title: resolvedTitle,
      actions: resolvedActions,
      flexibleSpace: resolvedFlexibleSpace,
      bottom: resolvedBottom,
      systemOverlayStyle: overlayStyle,
      iconTheme: iconTheme,
    );
  }

  /// Bouton de retour par défaut
  Widget _buildDefaultLeading(BuildContext context, {bool homeStyle = false}) {
    final themeIsDark = Theme.of(context).brightness == Brightness.dark;
    final useDarkStyle = isDark || themeIsDark || homeStyle;
    final hasCustomBg =
        homeStyle ||
        (backgroundColor != null && backgroundColor != Colors.transparent);
    if (homeStyle) {
      return GestureDetector(
        onTap: onBackTap ?? () => _handleBackNavigation(context),
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(
              AppDimensions.getButtonBorderRadius(context),
            ),
          ),
          child: const Icon(
            Icons.arrow_back_ios_new,
            size: 16,
            color: Colors.white,
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: onBackTap ?? () => _handleBackNavigation(context),
      child: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: actionButtonBackgroundColor != null
              ? actionButtonBackgroundColor!.withValues(alpha: 0.25)
              : (hasCustomBg
                    ? textColor.withValues(alpha: 0.15)
                    : (useDarkStyle
                          ? const Color(0xFF262626)
                          : AppColors.screenCardThemed(context))),
          borderRadius: BorderRadius.circular(
            AppDimensions.getButtonBorderRadius(context),
          ),
          boxShadow:
              (useDarkStyle ||
                  hasCustomBg ||
                  actionButtonBackgroundColor != null)
              ? null
              : AppDimensions.getSettingsCardShadow(context),
        ),
        child: Icon(
          Icons.arrow_back_ios_new,
          size: 16,
          color: (hasCustomBg && textColor != Colors.black)
              ? textColor
              : (useDarkStyle
                    ? Colors.white
                    : AppColors.screenTextPrimaryThemed(context)),
        ),
      ),
    );
  }

  /// Actions par défaut (favoris et partage)
  List<Widget> _buildDefaultActions() {
    return [
      AppBarIconButton(
        icon: Icons.favorite_border,
        isDark: isDark,
        onTap: () {},
      ),
      AppBarIconButton(icon: Icons.share, isDark: isDark, onTap: () {}),
      const SizedBox(width: 4),
    ];
  }

  /// Gestion de la navigation de retour
  void _handleBackNavigation(BuildContext context) {
    if (MainScreenWrapper.maybeOf(context) != null) {
      MainScreenWrapper.of(context).goBackToPreviousTab();
    } else {
      Navigator.of(context).pop();
    }
  }
}

/// Widget pour les boutons d'action dans l'AppBar
class AppBarIconButton extends StatelessWidget {
  final IconData icon;
  final bool isDark; // Gardé pour compatibilité mais ne sera plus utilisé
  final VoidCallback onTap;
  final Color? iconColor;
  final bool hasCustomBg;
  final Color? backgroundColor;

  const AppBarIconButton({
    super.key,
    required this.icon,
    this.isDark = false, // Gardé pour compatibilité mais ne sera plus utilisé
    required this.onTap,
    this.iconColor,
    this.hasCustomBg = false,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final themeIsDark = Theme.of(context).brightness == Brightness.dark;
    final useDarkStyle = isDark || themeIsDark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: backgroundColor != null
              ? backgroundColor!.withValues(alpha: 0.15)
              : (hasCustomBg
                    ? (iconColor ?? Colors.black).withValues(alpha: 0.15)
                    : (useDarkStyle
                          ? const Color(0xFF262626)
                          : AppColors.screenCardThemed(context))),
          borderRadius: BorderRadius.circular(
            AppDimensions.getButtonBorderRadius(context),
          ),
          boxShadow: (useDarkStyle || hasCustomBg || backgroundColor != null)
              ? null
              : AppDimensions.getSettingsCardShadow(context),
        ),
        child: Icon(
          icon,
          size: 18,
          color:
              iconColor ??
              (useDarkStyle
                  ? Colors.white
                  : AppColors.screenTextPrimaryThemed(context)),
        ),
      ),
    );
  }
}

/// Classe d'aide pour créer des actions personnalisées
class AppBarAction {
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  AppBarAction({required this.icon, required this.onTap, this.tooltip});

  Widget buildWidget(bool isDark) {
    Widget button = AppBarIconButton(icon: icon, isDark: isDark, onTap: onTap);

    if (tooltip != null) {
      button = Tooltip(message: tooltip!, child: button);
    }

    return button;
  }
}
