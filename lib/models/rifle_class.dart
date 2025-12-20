class RifleClass {
  final String id;
  final String name;
  final String description;
  final String icon; // IconData name or emoji
  final String imagePath; // Path to rifle image

  const RifleClass({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.imagePath,
  });
}

// Class descriptions for Sniper Rifles
final Map<String, RifleClass> rifleClassDescriptions = {
  'Accuracy Intl AW': RifleClass(
    id: 'accuracy_intl_aw',
    name: 'Accuracy Intl',
    description: 'High-precision tactical rifle system. Engineered for extreme accuracy.',
    icon: '🔫',
    imagePath: 'assets/converted_tflite/images/Accuracy Intl AW.jpg',
  ),
  'Barret M82': RifleClass(
    id: 'barret_m82',
    name: 'Barret M82',
    description: 'Semi-automatic .50 BMG rifle. Known for portability among .50 cal weapons.',
    icon: '🔫',
    imagePath: 'assets/converted_tflite/images/Barret M82.jpg',
  ),
  'CheyTac M200': RifleClass(
    id: 'cheytac_m200',
    name: 'CheyTac M200',
    description: 'Ultra-long-range precision rifle. Engineered for extreme distance shooting.',
    icon: '🔫',
    imagePath: 'assets/converted_tflite/images/CheyTac M200.jpg',
  ),
  'Dragunov SVD': RifleClass(
    id: 'dragunov_svd',
    name: 'Dragunov SVD',
    description: 'Soviet/Russian semi-automatic rifle. Wide adoption and proven capability.',
    icon: '🔫',
    imagePath: 'assets/converted_tflite/images/Dragunov SVD.png',
  ),
  'L115A3': RifleClass(
    id: 'l115a3',
    name: 'L115A3',
    description: 'British long-range precision rifle. Advanced tactical platform.',
    icon: '🔫',
    imagePath: 'assets/converted_tflite/images/L115A3.png',
  ),
  'M24 Sniper': RifleClass(
    id: 'm24_sniper',
    name: 'M24 Sniper',
    description: 'U.S. military bolt-action rifle. Standard precision sniper weapon.',
    icon: '🔫',
    imagePath: 'assets/converted_tflite/images/M24 Sniper.jpg',
  ),
  'Remington 700': RifleClass(
    id: 'remington_700',
    name: 'Remington 700',
    description: 'Reliable bolt-action rifle. Proven accuracy and performance.',
    icon: '🔫',
    imagePath: 'assets/converted_tflite/images/Remington 700.jpg',
  ),
  'Sako TRG': RifleClass(
    id: 'sako_trg',
    name: 'Sako TRG',
    description: 'Finnish precision rifle. Advanced ergonomics and accuracy.',
    icon: '🔫',
    imagePath: 'assets/converted_tflite/images/Sako TRG.jpg',
  ),
  'Steyr SSG04': RifleClass(
    id: 'steyr_ssg04',
    name: 'Steyr SSG04',
    description: 'Austrian bolt-action rifle. Compact and ergonomic precision platform.',
    icon: '🔫',
    imagePath: 'assets/converted_tflite/images/Steyr SSG04.jpg',
  ),
  'Tikka T3X': RifleClass(
    id: 'tikka_t3x',
    name: 'Tikka T3X',
    description: 'Finnish precision rifle. Modern design with superior accuracy.',
    icon: '🔫',
    imagePath: 'assets/converted_tflite/images/Tikka T3x.jpg',
  ),
};

/// Get RifleClass by label name, with fallback to generic description
RifleClass getRifleClass(String label) {
  // Try exact match first
  if (rifleClassDescriptions.containsKey(label)) {
    return rifleClassDescriptions[label]!;
  }
  
  // Try case-insensitive match
  final lowerLabel = label.toLowerCase();
  for (final entry in rifleClassDescriptions.entries) {
    if (entry.key.toLowerCase() == lowerLabel) {
      return entry.value;
    }
  }
  
  // Remove number prefixes (e.g., "0 Remington 700" -> "Remington 700")
  final cleanLabel = label.replaceAll(RegExp(r'^\d+\s+'), '').trim();
  
  // Try cleaned label match
  for (final entry in rifleClassDescriptions.entries) {
    if (entry.key.toLowerCase() == cleanLabel.toLowerCase()) {
      return entry.value;
    }
  }
  
  // Try partial/fuzzy matching for common variations
  final lowerClean = cleanLabel.toLowerCase();
  if (lowerClean.contains('remington') || lowerClean.contains('rem') || lowerClean.contains('700')) {
    return rifleClassDescriptions['Remington 700']!;
  }
  if (lowerClean.contains('accuracy') || lowerClean.contains('intl') || lowerClean.contains('aw')) {
    return rifleClassDescriptions['Accuracy Intl AW']!;
  }
  if (lowerClean.contains('barret') || lowerClean.contains('barrett') || lowerClean.contains('m82')) {
    return rifleClassDescriptions['Barret M82']!;
  }
  if (lowerClean.contains('cheytac') || lowerClean.contains('m200') || lowerClean.contains('chey')) {
    return rifleClassDescriptions['CheyTac M200']!;
  }
  if (lowerClean.contains('dragunov') || lowerClean.contains('svd')) {
    return rifleClassDescriptions['Dragunov SVD']!;
  }
  if (lowerClean.contains('l115')) {
    return rifleClassDescriptions['L115A3']!;
  }
  if (lowerClean.contains('m24')) {
    return rifleClassDescriptions['M24 Sniper']!;
  }
  if (lowerClean.contains('sako') || lowerClean.contains('trg')) {
    return rifleClassDescriptions['Sako TRG']!;
  }
  if (lowerClean.contains('steyr') || lowerClean.contains('ssg')) {
    return rifleClassDescriptions['Steyr SSG04']!;
  }
  if (lowerClean.contains('tikka') || lowerClean.contains('t3')) {
    return rifleClassDescriptions['Tikka T3X']!;
  }
  
  // Fallback to generic class with asset placeholder
  return RifleClass(
    id: label,
    name: label,
    description: 'Long-range precision rifle system. Engineered for accuracy.',
    icon: '🔫',
    imagePath: 'assets/converted_tflite/images/$cleanLabel.jpg',
  );
}
