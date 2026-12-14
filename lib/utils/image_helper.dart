import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ImageHelper {
  static Widget buildNetworkImage({
    required String? imageUrl,
    required String placeholder,
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    BorderRadius? borderRadius,
  }) {
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.circular(8),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.grey[200],
        ),
        child: imageUrl != null && imageUrl.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: imageUrl,
                width: width,
                height: height,
                fit: fit,
                // Les appelants passent parfois double.infinity (pleine largeur).
                memCacheWidth: width != null && width.isFinite ? (width * 2).round() : null,
                memCacheHeight: height != null && height.isFinite ? (height * 2).round() : null,
                errorWidget: (context, url, error) {
                  return Image.asset(
                    'assets/images/img-shcool-not-found.jpg',
                    width: width,
                    height: height,
                    fit: fit,
                    errorBuilder: (context, error, stackTrace) {
                      return _buildPlaceholder(placeholder);
                    },
                  );
                },
                placeholder: (context, url) {
                  return Container(
                    width: width,
                    height: height,
                    color: Colors.grey[100],
                    child: Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.grey[400]!,
                        ),
                      ),
                    ),
                  );
                },
              )
            : Image.asset(
                'assets/images/img-shcool-not-found.jpg',
                width: width,
                height: height,
                fit: fit,
                errorBuilder: (context, error, stackTrace) {
                  return _buildPlaceholder(placeholder);
                },
              ),
      ),
    );
  }

  static Widget _buildPlaceholder(String placeholder) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.grey[300]!,
            Colors.grey[400]!,
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.image_outlined,
              size: 40,
              color: Colors.grey[600],
            ),
            const SizedBox(height: 8),
            Text(
              placeholder,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
