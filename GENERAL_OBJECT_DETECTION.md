## General Object Detection Implementation

Your Sniper Rifle app now supports BOTH:
1. **Rifle Detection** - Your original model for detecting rifles
2. **General Object Detection** - Detect ANY object like apples, oranges, cars, people, etc.

### What Was Added:

#### 1. **New Dependency** 
- `google_ml_kit: ^0.14.0` - For general object detection

#### 2. **GeneralObjectDetector Class** (`lib/services/classifier.dart`)
- Uses Google ML Kit's object detection
- Can detect 1000+ common objects
- Returns object labels with confidence scores and bounding boxes
- Works with both camera and gallery images

#### 3. **Updated Provider** (`lib/providers/classifier_provider.dart`)
- `useRifleDetection` - Toggle between modes
- `setDetectionMode(bool isRifleMode)` - Switch detection mode
- Automatically initializes the correct detector
- `classifyFile()` - Works with both modes

#### 4. **UI Toggle in Camera Screen** (`lib/screens/detection_screen.dart`)
- Toggle button at top of camera screen
- "Rifles" mode - Your original rifle detection
- "Any Object" mode - Detects objects like apples, cars, animals, etc.
- Results dialog title changes based on detection mode

### How to Use:

1. **Open the app** - Go to Detection Screen
2. **Tap the toggle** at the top to switch modes:
   - "Rifles" = Your rifle classifier
   - "Any Object" = General object detection
3. **Capture or pick image**
4. **See results** with detected object name and confidence

### Example Detections (Any Object Mode):
✅ Apple
✅ Orange  
✅ Person
✅ Car
✅ Dog
✅ Cup
✅ Chair
... and 1000+ more!

### Notes:
- Rifle detection mode keeps your original rifle classification
- General object detection uses ML Kit (no model download needed!)
- Both modes save to history
- Confidence scores are normalized to 0-100%
- Works with camera capture AND gallery images
