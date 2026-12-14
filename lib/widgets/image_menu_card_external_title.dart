import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../config/app_colors.dart';
import '../services/text_size_service.dart';
import '../config/app_dimensions.dart';
import '../widgets/module_guard.dart';
import '../services/module_access_service.dart';

class ImageMenuCardExternalTitle extends StatelessWidget {
  final int index;
  final String cardKey;
  final String? title;
  final String? subtitle;
  final String? overtitle;
  final Color? overtitleColor;
  final String? imagePath;
  final IconData? iconData;
  final bool isDark;
  final IconData? icon;
  final Color? color;
  final String? location;
  final Color? backgroundColor;
  final Color? textColor;
  final String? actionText;
  final Color? actionTextColor;
  final double? actionTextFontSize;
  final String? tag;
  final String? tag2;
  final Color? tag2Color;
  final double? width;
  final double? height;
  final double? imageHeight;
  final double? externalTitleSpacing;
  final int titleMaxLines;
  final double imageFlex;
  final double? imageBorderRadius;
  final double? titleFontSize;
  final double? subtitleFontSize;
  final String? buttonText;
  final Color? buttonColor;
  final Color? buttonTextColor;
  final VoidCallback? onButtonTap;
  final VoidCallback onTap;
  final bool enableGradient;
  final bool centerTitle;
  final bool allowLineBreak;
  final bool enableInnerBorder;
  final bool enableOuterBorder;
  final Color? innerBorderColor;
  final Color? outerBorderColor;
  final double innerBorderWidth;
  final double outerBorderWidth;
  final double doubleBorderGap;
  final bool showPlayIcon;
  final String moduleIdentifiant;

  /// Identifiants de modules déverrouillés pour l'enfant actuellement affiché
  /// par l'établissement (en plus de l'abonnement du parent) — voir
  /// `ModuleGuard.extraUnlockedIdentifiants`.
  final Set<String> extraUnlockedIdentifiants;

  const ImageMenuCardExternalTitle({
    super.key,
    required this.index,
    required this.cardKey,
    this.title,
    this.subtitle,
    this.overtitle,
    this.overtitleColor,
    this.imagePath,
    this.iconData,
    this.isDark = false, // Gardé pour compatibilité mais ne sera plus utilisé
    this.icon,
    this.color,
    this.location,
    this.backgroundColor,
    this.textColor,
    this.actionText,
    this.actionTextColor,
    this.actionTextFontSize,
    this.tag,
    this.tag2,
    this.tag2Color,
    this.width,
    this.height,
    this.imageHeight,
    this.externalTitleSpacing = 8.0,
    this.titleMaxLines = 3,
    this.imageFlex = 7.0,
    this.imageBorderRadius = 20.0,
    this.titleFontSize = 12.0,
    this.subtitleFontSize,
    this.buttonText,
    this.buttonColor,
    this.buttonTextColor,
    this.onButtonTap,
    this.enableGradient = false,
    this.centerTitle = false,
    this.allowLineBreak = false,
    required this.onTap,
    this.enableInnerBorder = false,
    this.enableOuterBorder = false,
    this.innerBorderColor,
    this.outerBorderColor,
    this.innerBorderWidth = 2.5,
    this.outerBorderWidth = 1.5,
    this.doubleBorderGap = 3.0,
    this.showPlayIcon = false, // Par défaut, ne pas afficher l'icône de play
    this.moduleIdentifiant = '',
    this.extraUnlockedIdentifiants = const {},
  });

  @override
  Widget build(BuildContext context) {
    final textSizeService = TextSizeService();
    final bool isTablet = AppDimensions.isTablet(context) ||
        AppDimensions.isLargeTablet(context) ||
        AppDimensions.isDesktop(context);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 350 + index * 80),
      curve: Curves.easeOutCubic,
      builder: (context, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(20 * (1 - v), 0),
          child: GestureDetector(
            onTap: () {
              if (moduleIdentifiant.isNotEmpty &&
                  !ModuleAccessService().isModuleAccessible(moduleIdentifiant)) {
                ModuleGuard.showLockedDialog(context);
              } else {
                onTap();
              }

            },
            child: SizedBox(
              height: height,
              child: height == null
                  ? SingleChildScrollView(
                      physics: const NeverScrollableScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: centerTitle
                            ? CrossAxisAlignment.center
                            : CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            height: imageHeight ?? width ?? 70,
                            child: _buildCardWithDoubleBorder(context),
                          ),
                          if (title?.isNotEmpty == true) ...[
                            SizedBox(height: externalTitleSpacing ?? 4),
                            _buildTextContent(context, textSizeService),
                          ],
                        ],
                      ),
                    )
                  : Column(
                      crossAxisAlignment: centerTitle
                          ? CrossAxisAlignment.center
                          : CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Expanded(
                          child: _buildCardWithDoubleBorder(context),
                        ),
                        if (title?.isNotEmpty == true) ...[
                          SizedBox(height: externalTitleSpacing ?? 4),
                          _buildTextContent(context, textSizeService),
                        ],
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextContent(BuildContext context, TextSizeService textSizeService) {
    final bool isTablet = AppDimensions.isTablet(context) ||
        AppDimensions.isLargeTablet(context) ||
        AppDimensions.isDesktop(context);

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: width ?? double.infinity,
      ),
      child: Padding(
        padding: EdgeInsets.only(right: centerTitle ? 0 : 4),
        child: Column(
          crossAxisAlignment: centerTitle
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          mainAxisSize: centerTitle
              ? MainAxisSize.max
              : MainAxisSize.min,
          children: [
            if (overtitle?.isNotEmpty == true) ...[
              SizedBox(
                width: centerTitle ? double.infinity : null,
                child: Text(
                  overtitle!,
                  style: TextStyle(
                    fontSize: textSizeService.getScaledFontSize(9),
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                    color: overtitleColor ??
                        textColor?.withValues(alpha: 0.6) ??
                        AppColors.screenTextSecondaryThemed(context),
                  ),
                  textAlign: centerTitle ? TextAlign.center : null,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 2),
            ],
            Builder(
              builder: (context) {
                final double defaultFontSize = isTablet ? 14 : 11;
                final fs = textSizeService.getScaledFontSize(
                  titleFontSize ?? defaultFontSize,
                );
                final maxL = allowLineBreak ? titleMaxLines : 1;
                final titleHeight = fs * maxL * 1.4;
                return SizedBox(
                  width: centerTitle ? double.infinity : null,
                  height: titleHeight,
                  child: Align(
                    alignment: centerTitle
                        ? Alignment.topCenter
                        : Alignment.topLeft,
                    child: Text(
                      title!,
                      style: TextStyle(
                        fontSize: fs,
                        fontWeight: FontWeight.w700,
                        color: textColor ??
                            AppColors.screenTextPrimaryThemed(
                              context,
                            ),
                      ),
                      textAlign:
                          centerTitle ? TextAlign.center : null,
                      maxLines: maxL,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                );
              },
            ),
            if (subtitle?.isNotEmpty == true) ...[
              const SizedBox(height: 1),
              SizedBox(
                width: centerTitle ? double.infinity : null,
                child: Text(
                  subtitle!,
                  style: TextStyle(
                    fontSize: textSizeService.getScaledFontSize(
                      subtitleFontSize ?? (isTablet ? 11 : 9),
                    ),
                    fontWeight: FontWeight.w500,
                    color: textColor?.withValues(alpha: 0.7) ??
                        AppColors.screenTextSecondaryThemed(context),
                  ),
                  textAlign:
                      centerTitle ? TextAlign.center : null,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
            if (actionText != null) ...[
              const SizedBox(height: 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      actionText!,
                      style: TextStyle(
                        fontSize: textSizeService.getScaledFontSize(
                          actionTextFontSize ?? 13,
                        ),
                        fontWeight: FontWeight.w700,
                        color: actionTextColor ??
                            color ??
                            AppColors.screenOrange,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (buttonText != null) ...[
                    const SizedBox(width: 4),
                    _buildSmallButton(textSizeService),
                  ],
                ],
              ),
            ] else if (location != null) ...[
              const SizedBox(height: 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 10,
                          color: textColor?.withValues(alpha: 0.5) ??
                              AppColors.screenTextTertiary(context),
                        ),
                        const SizedBox(width: 2),
                        Flexible(
                          child: Text(
                            location!,
                            style: TextStyle(
                              fontSize: textSizeService
                                  .getScaledFontSize(9),
                              color: textColor?.withValues(alpha: 0.5) ??
                                  AppColors.screenTextTertiary(context),
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (buttonText != null) ...[
                    const SizedBox(width: 4),
                    _buildSmallButton(textSizeService),
                  ],
                ],
              ),
            ] else if (buttonText != null) ...[
              const SizedBox(height: 2),
              SizedBox(
                width: double.infinity,
                height: 26,
                child: ElevatedButton(
                  onPressed: onButtonTap ?? () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: buttonColor ??
                        color ??
                        AppColors.screenOrange,
                    foregroundColor:
                        buttonTextColor ?? Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: Text(
                    buttonText!,
                    style: TextStyle(
                      fontSize: textSizeService
                          .getScaledFontSize(10),
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCardWithDoubleBorder(BuildContext context) {
    final radius = imageBorderRadius ?? 20.0;
    final effectiveColor = color ?? AppColors.screenOrange;

    Widget card = _buildBaseCard(context, radius);

    if (enableInnerBorder) {
      card = Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius + innerBorderWidth),
          border: Border.all(
            color: innerBorderColor ?? effectiveColor,
            width: innerBorderWidth,
          ),
        ),
        child: card,
      );
    }

    if (enableInnerBorder && enableOuterBorder) {
      card = Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(
            radius + innerBorderWidth + doubleBorderGap,
          ),
          color: AppColors.screenSurfaceThemed(context),
        ),
        padding: EdgeInsets.all(doubleBorderGap),
        child: card,
      );
    }

    if (enableOuterBorder) {
      card = Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(
            radius + innerBorderWidth + doubleBorderGap + outerBorderWidth,
          ),
          border: Border.all(
            color: (outerBorderColor ?? effectiveColor).withValues(alpha: 0.45),
            width: outerBorderWidth,
          ),
        ),
        child: card,
      );
    }

    return SizedBox(
      width: width ?? double.infinity,
      child: moduleIdentifiant.isNotEmpty
          ? ModuleGuard(
              moduleIdentifiant: moduleIdentifiant,
              extraUnlockedIdentifiants: extraUnlockedIdentifiants,
              child: card,
            )
          : card,
    );
  }

  Widget _buildBaseCard(BuildContext context, double radius) {
    return Container(
      width: width ?? double.infinity,
      decoration: BoxDecoration(
        color: AppColors.actionMenuCardBg(context),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: Stack(
              children: [
                Positioned.fill(
                  child: ColoredBox(
                    color: Colors.transparent,
                    child: _buildImageOrIcon(context),
                  ),
                ),
                if (enableGradient)
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.1),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Toujours afficher un espace pour le badge pour éviter le décalage
                    Positioned(
            top: 8,
            right: 8,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (tag != null && tag!.trim().isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(left: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      tag!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                if (tag2 != null && tag2!.trim().isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(left: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: tag2Color ?? Colors.grey,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      tag2!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Icône de play au centre pour les vidéos (affichage conditionnel)
          if (showPlayIcon)
            Positioned.fill(
              child: Center(
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.6),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.8),
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.play_arrow,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSmallButton(TextSizeService textSizeService) {
    return SizedBox(
      height: 22,
      child: ElevatedButton(
        onPressed: onButtonTap ?? () {},
        style: ElevatedButton.styleFrom(
          backgroundColor: buttonColor ?? color ?? AppColors.screenOrange,
          foregroundColor: buttonTextColor ?? Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Text(
          buttonText!,
          style: TextStyle(
            fontSize: textSizeService.getScaledFontSize(8),
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Widget _buildImageOrIcon(BuildContext context) {
    if (imagePath != null && imagePath!.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: imagePath!,
        fit: BoxFit.cover,
        memCacheWidth: 160,
        memCacheHeight: 160,
        errorWidget: (_, _, _) => Image.asset(
          'assets/images/img-shcool-not-found.jpg',
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Icon(
            icon ?? Icons.image,
            color: color ?? AppColors.screenOrange,
            size: 40,
          ),
        ),
        placeholder: (_, _) => Center(
          child: Icon(
            icon ?? Icons.image,
            color: (color ?? AppColors.screenOrange).withValues(alpha: 0.5),
            size: 40,
          ),
        ),
      );
    }

    if (imagePath != null && imagePath!.startsWith('assets/')) {
      return Image.asset(
        imagePath!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Icon(
          icon ?? Icons.image,
          color: color ?? AppColors.screenOrange,
          size: 40,
        ),
      );
    }

    if (imagePath == null) {
      return Image.asset(
        'assets/images/img-shcool-not-found.jpg',
        fit: BoxFit.cover,
      );
    }

    if (iconData != null) {
      return Icon(iconData, color: color ?? AppColors.screenOrange, size: 40);
    }

    return Icon(
      icon ?? Icons.image,
      color: color ?? AppColors.screenOrange,
      size: 40,
    );
  }
}