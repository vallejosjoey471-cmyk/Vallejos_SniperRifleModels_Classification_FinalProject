import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import '../services/classifier.dart';

class SniperRifleModelsProvider extends ChangeNotifier {
  final SniperRifleModels classifier = SniperRifleModels();
  final GeneralObjectDetector generalDetector = GeneralObjectDetector();
  
  bool initialized = false;
  bool generalDetectorInitialized = false;
  
  // Detection mode: true = rifle detection, false = general object detection
  bool useRifleDetection = true;

  List<Map<String, dynamic>> lastResults = [];

  Future<void> init() async {
    if (useRifleDetection) {
      await classifier.loadModelAndLabels();
    } else {
      await generalDetector.initialize();
      generalDetectorInitialized = true;
    }
    initialized = true;
    notifyListeners();
  }

  List<String> getAllLabels() {
    if (!initialized) {
      return [];
    }
    return classifier.labels;
  }

  /// Switch between rifle detection and general object detection
  Future<void> setDetectionMode(bool isRifleMode) async {
    useRifleDetection = isRifleMode;
    initialized = false;
    generalDetectorInitialized = false;
    await init();
  }

  Future<List<Map<String, dynamic>>> classifyFile(File file) async {
    if (!initialized) await init();
    
    List<Map<String, dynamic>> results;
    if (useRifleDetection) {
      results = await classifier.classifyImage(file);
    } else {
      results = await generalDetector.detectObjects(file);
    }
    
    lastResults = results;
    notifyListeners();
    return results;
  }

  Future<File> saveImageToAppDir(File file) async {
    final appDir = await getApplicationDocumentsDirectory();
    final dest = File(
      '${appDir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    return await file.copy(dest.path);
  }

  @override
  void dispose() {
    generalDetector.dispose();
    super.dispose();
  }
}
