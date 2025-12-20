import 'package:flutter/material.dart';
import '../models/rifle_class.dart';
import '../theme/app_theme.dart';

class ClassCard extends StatelessWidget {
  final RifleClass rifleClass;
  final VoidCallback? onTap;

  const ClassCard({
    super.key,
    required this.rifleClass,
    this.onTap,
  });

  Widget _buildImagePlaceholder(BuildContext context) {
    return Container(
      color: AppTheme.primaryAccent.withOpacity(0.1),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              rifleClass.icon,
              style: const TextStyle(fontSize: 48),
            ),
            const SizedBox(height: 8),
            Text(
              'Image not found',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              rifleClass.imagePath,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.textSecondary,
                fontSize: 10,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Debug: print image path
    print('Loading image: ${rifleClass.name} -> ${rifleClass.imagePath}');
    
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppTheme.primaryAccent, width: 2),
        ),
        color: const Color(0xFF1a1a1a),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image at the top - takes up most of the space
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(14),
                    topRight: Radius.circular(14),
                  ),
                  color: const Color(0xFF0d1a0d),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(14),
                    topRight: Radius.circular(14),
                  ),
                  child: rifleClass.imagePath.startsWith('http')
                      ? Image.network(
                          rifleClass.imagePath,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return _buildImagePlaceholder(context);
                          },
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Center(
                              child: SizedBox(
                                width: 30,
                                height: 30,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppTheme.accentLight,
                                  ),
                                ),
                              ),
                            );
                          },
                        )
                      : Image.asset(
                          rifleClass.imagePath,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            print('Image load error for ${rifleClass.imagePath}: $error');
                            return _buildImagePlaceholder(context);
                          },
                        ),
                ),
              ),
            ),
            // Name section at bottom
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF1a1a1a),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(14),
                  bottomRight: Radius.circular(14),
                ),
                border: Border(
                  top: BorderSide(
                    color: AppTheme.primaryAccent.withOpacity(0.3),
                    width: 1,
                  ),
                ),
              ),
              child: Text(
                rifleClass.name,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppTheme.accentLight,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
