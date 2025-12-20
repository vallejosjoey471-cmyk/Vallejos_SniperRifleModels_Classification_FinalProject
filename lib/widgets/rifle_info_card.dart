import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class RifleInfoCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final String description;
  final VoidCallback? onTap;

  const RifleInfoCard({
    super.key,
    required this.title,
    required this.icon,
    this.description = 'No additional info available',
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(Dimens.paddingL),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(Dimens.paddingM),
                decoration: BoxDecoration(
                  color: AppTheme.primaryAccent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(Dimens.radiusM),
                ),
                child: Icon(
                  icon,
                  color: AppTheme.accentLight,
                  size: Dimens.iconSizeL,
                ),
              ),
              const SizedBox(width: Dimens.paddingL),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodyMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: AppTheme.textSecondary,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
