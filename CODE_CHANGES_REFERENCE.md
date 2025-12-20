# CODE CHANGES REFERENCE

## 1. pubspec.yaml
```yaml
dependencies:
  # ... existing dependencies ...
  
  # ML / Image
  tflite_flutter: ^0.12.1
  image: ^3.3.0
  google_ml_kit: ^0.14.0  ← NEW
```

## 2. lib/services/classifier.dart
```dart
// NEW IMPORT
import 'package:google_ml_kit/google_ml_kit.dart';

// EXISTING CLASS: SniperRifleModels (unchanged)
class SniperRifleModels { ... }

// NEW CLASS: General object detection
class GeneralObjectDetector {
  late ObjectDetector _objectDetector;

  Future<void> initialize() async {
    final options = ObjectDetectorOptions(
      mode: DetectionMode.single,
      classifyObjects: true,
      multipleObjects: true,
    );
    _objectDetector = GoogleMlKit.vision.objectDetector(options);
  }

  Future<List<Map<String, dynamic>>> detectObjects(File imageFile) async {
    try {
      final inputImage = InputImage.fromFile(imageFile);
      final objects = await _objectDetector.processImage(inputImage);
      
      List<Map<String, dynamic>> results = [];
      
      for (final object in objects) {
        results.add({
          'label': object.labels.isNotEmpty 
              ? object.labels.first.text 
              : 'Unknown',
          'confidence': object.labels.isNotEmpty 
              ? object.labels.first.confidence 
              : 0.0,
          'bounds': {
            'left': object.boundingBox.left,
            'top': object.boundingBox.top,
            'right': object.boundingBox.right,
            'bottom': object.boundingBox.bottom,
          }
        });
      }
      
      results.sort((a, b) =>
          (b['confidence'] as double).compareTo(a['confidence'] as double));
      
      await inputImage.close();
      return results;
    } catch (e) {
      print('Error detecting objects: $e');
      return [];
    }
  }

  Future<void> dispose() async {
    await _objectDetector.close();
  }
}
```

## 3. lib/providers/classifier_provider.dart
```dart
class SniperRifleModelsProvider extends ChangeNotifier {
  final SniperRifleModels classifier = SniperRifleModels();
  final GeneralObjectDetector generalDetector = GeneralObjectDetector(); // NEW
  
  bool initialized = false;
  bool generalDetectorInitialized = false; // NEW
  bool useRifleDetection = true; // NEW - detection mode flag

  Future<void> init() async {
    if (useRifleDetection) {
      await classifier.loadModelAndLabels();
    } else {
      await generalDetector.initialize(); // NEW
      generalDetectorInitialized = true;   // NEW
    }
    initialized = true;
    notifyListeners();
  }

  // NEW METHOD: Switch detection mode
  Future<void> setDetectionMode(bool isRifleMode) async {
    useRifleDetection = isRifleMode;
    initialized = false;
    generalDetectorInitialized = false;
    await init();
  }

  // MODIFIED: classifyFile now handles both modes
  Future<List<Map<String, dynamic>>> classifyFile(File file) async {
    if (!initialized) await init();
    
    List<Map<String, dynamic>> results;
    if (useRifleDetection) {
      results = await classifier.classifyImage(file);
    } else {
      results = await generalDetector.detectObjects(file); // NEW
    }
    
    lastResults = results;
    notifyListeners();
    return results;
  }

  // NEW METHOD: Cleanup
  @override
  void dispose() {
    generalDetector.dispose();
    super.dispose();
  }

  // ... other methods unchanged ...
}
```

## 4. lib/screens/detection_screen.dart

### Key Changes:

**A) Toggle Widget Added (in build method):**
```dart
// Detection Mode Toggle - NEW
Positioned(
  top: 16,
  left: 16,
  right: 16,
  child: Consumer<SniperRifleModelsProvider>(
    builder: (context, provider, _) {
      return Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF5dd167), width: 1),
        ),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () async {
                  await provider.setDetectionMode(true);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: provider.useRifleDetection
                        ? const Color(0xFF5dd167)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'Rifles',
                    style: TextStyle(
                      color: provider.useRifleDetection
                          ? Colors.black
                          : Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: GestureDetector(
                onTap: () async {
                  await provider.setDetectionMode(false);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: !provider.useRifleDetection
                        ? const Color(0xFF5dd167)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'Any Object',
                    style: TextStyle(
                      color: !provider.useRifleDetection
                          ? Colors.black
                          : Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  ),
),
```

**B) Modified _captureAndClassify:**
```dart
// Check detection mode before mapping labels
final mappedClassName = classifier.useRifleDetection
    ? getRifleClass(label).name
    : label;

// Pass detection mode to dialog
_showResultsDialog(results, classifier.useRifleDetection);
```

**C) Modified _pickImageFromGallery:**
```dart
// Same changes as _captureAndClassify
final mappedClassName = classifier.useRifleDetection
    ? getRifleClass(label).name
    : label;

_showResultsDialog(results, classifier.useRifleDetection);
```

**D) Modified _showResultsDialog:**
```dart
// Now accepts detection mode parameter
void _showResultsDialog(
    List<Map<String, dynamic>> results, 
    bool isRifleDetection) {  // NEW PARAMETER
  
  // Label handling based on mode
  final topResultLabel = topResult != null 
      ? (isRifleDetection 
          ? getRifleClass(topResult['label'] ?? 'Unknown').name
          : (topResult['label'] ?? 'Unknown'))
      : 'Unknown';

  // Title changes based on mode
  Text(
    isRifleDetection 
      ? 'Rifle Detection Results' 
      : 'Object Detection Results',
    style: const TextStyle(color: Color(0xFF5dd167), fontSize: 18),
  ),
  
  // ... rest of dialog
}
```

---

## FLOW DIAGRAM

```
User Opens App
      ↓
Detection Screen Loaded
      ↓
See Toggle: "Rifles" | "Any Object"
      ↓
┌─ User Taps "Any Object" ──────────┐
│                                    │
│ provider.setDetectionMode(false)   │
│         ↓                          │
│ generalDetector.initialize()       │
│         ↓                          │
│ Ready for detection                │
│                                    │
└────────────────────────────────────┘
      ↓
User Takes/Picks Image
      ↓
_captureAndClassify() / _pickImageFromGallery()
      ↓
classifier.classifyFile(imageFile)
      ↓
   IF useRifleDetection:
      classifier.classifyImage() → Rifle detection
   ELSE:
      generalDetector.detectObjects() → Any object
      ↓
Results + Detection Mode → _showResultsDialog()
      ↓
Display Results (with proper label format)
      ↓
Save to History (with mapped label)
```

---

All files are now ready for production! 🚀
