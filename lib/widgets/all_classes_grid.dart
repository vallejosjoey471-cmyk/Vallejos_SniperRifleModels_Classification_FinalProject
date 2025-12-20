import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/classifier_provider.dart';
import '../models/rifle_class.dart';
import 'class_card.dart';
import '../theme/app_theme.dart';

class AllClassesGrid extends StatefulWidget {
  final Function(String classLabel)? onClassTap;

  const AllClassesGrid({
    super.key,
    this.onClassTap,
  });

  @override
  State<AllClassesGrid> createState() => _AllClassesGridState();
}

class _AllClassesGridState extends State<AllClassesGrid> {
  late Future<void> _initFuture;

  @override
  void initState() {
    super.initState();
    _initFuture = _initClassifier();
  }

  Future<void> _initClassifier() async {
    final provider = context.read<SniperRifleModelsProvider>();
    if (!provider.initialized) {
      await provider.init();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _initFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppTheme.accentLight),
                ),
                const SizedBox(height: 16),
                Text(
                  'Loading rifle classes...',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  color: AppTheme.dangerColor,
                  size: 48,
                ),
                const SizedBox(height: 16),
                Text(
                  'Error loading classes',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.dangerColor,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  snapshot.error.toString(),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          );
        }

        return Consumer<SniperRifleModelsProvider>(
          builder: (context, provider, _) {
            final labels = provider.getAllLabels();

            if (labels.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.folder_open,
                      color: AppTheme.textSecondary,
                      size: 48,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No rifle classes available',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Available Rifle Classes',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: AppTheme.accentLight,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tap on any class to view details or classify',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.75,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                    ),
                    itemCount: labels.length,
                    itemBuilder: (context, index) {
                      final label = labels[index];
                      final rifleClass = getRifleClass(label);

                      return ClassCard(
                        rifleClass: rifleClass,
                        onTap: () {
                          widget.onClassTap?.call(label);
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
