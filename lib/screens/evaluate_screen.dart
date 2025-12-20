import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/history_provider.dart';

class EvaluateScreen extends StatefulWidget {
  const EvaluateScreen({super.key});

  @override
  State<EvaluateScreen> createState() => _EvaluateScreenState();
}

class _EvaluateScreenState extends State<EvaluateScreen> {
  bool _showErrorsOnly = false;

  static const Map<String, Color> rifleClassColors = {
    'Accuracy Intl AW': Color(0xFF4CAF50),
    'Barret M82': Color(0xFF2196F3),
    'CheyTac M200': Color(0xFF9C27B0),
    'Dragunov SVD': Color(0xFF000000),
    'L115A3': Color(0xFF00BCD4),
    'M24 Sniper': Color(0xFFFF9800),
    'Remington 700': Color(0xFFF44336),
    'Sako TRG': Color(0xFF607D8B),
    'Steyr SSG04': Color(0xFF795548),
    'Tikka T3X': Color(0xFF9E9E9E),
  };

  Color _getColorForRifle(String label) {
    return rifleClassColors[label] ?? Color(0xFF808080);
  }

  @override
  Widget build(BuildContext context) {
    final hp = Provider.of<HistoryProvider>(context);
    final items = hp.items;

    final totalDetections = items.length;
    
    double avgConfidence = 0;
    if (items.isNotEmpty) {
      avgConfidence = items.fold(0.0, (sum, item) => sum + item.confidence) / items.length;
    }

    final labelCounts = <String, int>{};
    final labelConfidences = <String, List<double>>{};
    
    for (final item in items) {
      labelCounts[item.label] = (labelCounts[item.label] ?? 0) + 1;
      labelConfidences.putIfAbsent(item.label, () => []).add(item.confidence);
    }

    final sortedDistribution = labelCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      backgroundColor: const Color(0xFF1a1a1a),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1a1a1a),
        elevation: 0,
        title: const Text('Analytics', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
      ),
      body: items.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.analytics,
                    size: 64,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No Data Yet',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Detections will appear here',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Dashboard Title
                  const Text(
                    'Dashboard',
                    style: TextStyle(
                      color: Color(0xFF5dd167),
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Filter Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2a2a2a),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF444444), width: 1),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.list, color: Colors.grey, size: 18),
                            const SizedBox(width: 8),
                            const Text('All', style: TextStyle(color: Colors.white)),
                            const SizedBox(width: 8),
                            Icon(Icons.tune, color: Colors.grey, size: 18),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          const Text('Show errors only', style: TextStyle(color: Colors.grey, fontSize: 12)),
                          const SizedBox(width: 8),
                          Switch(
                            value: _showErrorsOnly,
                            onChanged: (value) => setState(() => _showErrorsOnly = value),
                            activeColor: const Color(0xFF5dd167),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Metrics Grid
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.2,
                    children: [
                      _buildMetricCard('Total Detections', '$totalDetections', Colors.grey),
                      _buildMetricCard('Overall Accuracy', '${(avgConfidence * 100).toStringAsFixed(1)}%', Colors.grey),
                      _buildMetricCard('Verification Rate', '0.0%', const Color(0xFF5dd167)),
                      _buildMetricCard('Error Rate', '${(100 - avgConfidence * 100).toStringAsFixed(1)}%', const Color(0xFFFFA500)),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Daily Activity Section
                  const Text(
                    'Daily Activity',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildDailyActivityChart(items),
                  const SizedBox(height: 32),

                  // Per-Class Performance Section
                  const Text(
                    'Per-Class Performance',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...sortedDistribution.map((entry) {
                    final avgAccuracy = labelConfidences[entry.key]!.fold(0.0, (sum, conf) => sum + conf) / labelConfidences[entry.key]!.length;
                    final color = _getColorForRifle(entry.key);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF2a2a2a),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 40,
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    entry.key,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    'Detections: ${entry.value}',
                                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text(
                                  'Accuracy',
                                  style: TextStyle(color: Colors.grey, fontSize: 12),
                                ),
                                Text(
                                  '${(avgAccuracy * 100).toStringAsFixed(1)}%',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
    );
  }

  Widget _buildMetricCard(String label, String value, Color valueColor) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2a2a2a),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF444444), width: 1),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyActivityChart(List items) {
    final dailyData = <String, int>{};
    for (final item in items) {
      final date = DateTime.fromMillisecondsSinceEpoch(item.timestamp * 1000);
      final dateStr = '${date.month}/${date.day}';
      dailyData[dateStr] = (dailyData[dateStr] ?? 0) + 1;
    }

    final sortedDates = dailyData.keys.toList()..sort();
    final maxCount = dailyData.values.reduce((a, b) => a > b ? a : b);

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2a2a2a),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF444444), width: 1),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2196F3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text('Detections', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  const SizedBox(width: 16),
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFF4CAF50),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text('Accuracy', style: TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: sortedDates.map((date) {
                final count = dailyData[date]!;
                final height = (count / maxCount) * 100;
                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: 28,
                      height: height,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2196F3),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(4),
                          topRight: Radius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      date,
                      style: const TextStyle(color: Colors.grey, fontSize: 10),
                      textAlign: TextAlign.center,
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
