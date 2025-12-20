import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../widgets/rifle_info_card.dart';

class ClassInfoScreen extends StatefulWidget {
  const ClassInfoScreen({super.key});

  @override
  State<ClassInfoScreen> createState() => _ClassInfoScreenState();
}

class _ClassInfoScreenState extends State<ClassInfoScreen> {
  List<String> labels = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLabels();
  }

  Future<void> _loadLabels() async {
    final text = await rootBundle.loadString('assets/converted_tflite/labels.txt');
    setState(() {
      labels = text
          .split('\n')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sniper Rifle Models'),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : labels.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.library_books,
                        size: 64,
                        color: AppTheme.textSecondary,
                      ),
                      const SizedBox(height: Dimens.paddingL),
                      Text(
                        'No Models Available',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(Dimens.paddingL),
                    child: Column(
                      children: [
                        Text(
                          'Available Models (${labels.length})',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: Dimens.paddingL),
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: labels.length,
                          itemBuilder: (context, i) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: Dimens.paddingM),
                              child: RifleInfoCard(
                                title: labels[i],
                                icon: Icons.snooze,
                                description: 'Sniper rifle model classification',
                                onTap: () => _showRifleDetails(context, labels[i]),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }

  void _showRifleDetails(BuildContext context, String rifleModel) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Dimens.radiusL),
        ),
      ),
      builder: (context) => SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(Dimens.paddingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.dividerColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: Dimens.paddingL),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(Dimens.paddingM),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryAccent.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(Dimens.radiusM),
                    ),
                    child: const Icon(
                      Icons.snooze,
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
                          rifleModel,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Sniper Rifle Model',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Dimens.paddingXL),
              Text(
                'Information',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: Dimens.paddingM),
              _buildInfoRow('Classification', 'Sniper Rifle'),
              _buildInfoRow('Type', 'Precision Weapon'),
              _buildInfoRow('Status', 'Detected'),
              const SizedBox(height: Dimens.paddingXL),
              Text(
                'Notes',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: Dimens.paddingM),
              Container(
                padding: const EdgeInsets.all(Dimens.paddingM),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceLight,
                  borderRadius: BorderRadius.circular(Dimens.radiusM),
                ),
                child: Text(
                  'Detailed information about this rifle model will be available in future updates.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              const SizedBox(height: Dimens.paddingXL),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Dimens.paddingM),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondary,
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.accentLight,
                ),
          ),
        ],
      ),
    );
  }
}
