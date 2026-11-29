import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

bool isPublicProductImage(String value) {
  final uri = Uri.tryParse(value.trim());
  return uri != null &&
      uri.scheme == 'https' &&
      uri.host.endsWith('.supabase.co') &&
      uri.userInfo.isEmpty &&
      !uri.hasQuery &&
      !uri.hasFragment &&
      uri.normalizePath().path.startsWith(
        '/storage/v1/object/public/productos/',
      ) &&
      uri.path.length > '/storage/v1/object/public/productos/'.length;
}

class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.url,
    required this.title,
    this.fit = BoxFit.cover,
  });
  final String? url;
  final String title;
  final BoxFit fit;
  Widget _fallback() => const ColoredBox(
    color: AppColors.secondary,
    child: Center(
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.image_not_supported_outlined,
              color: AppColors.accent,
              size: 34,
            ),
            SizedBox(height: 8),
            Text('Imagen no disponible', textAlign: TextAlign.center),
          ],
        ),
      ),
    ),
  );
  @override
  Widget build(BuildContext context) {
    if (url == null || !isPublicProductImage(url!)) return _fallback();
    return Image.network(
      url!,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      cacheWidth: 900,
      semanticLabel: 'Portada de $title',
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : const ColoredBox(
              color: AppColors.secondary,
              child: Center(child: CircularProgressIndicator()),
            ),
      errorBuilder: (context, error, stack) => _fallback(),
    );
  }
}
