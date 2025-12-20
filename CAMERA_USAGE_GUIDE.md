## 🎯 Camera Detection - Quick Start Guide

### HOW TO USE:

#### Step 1: Open Detection Screen
- Navigate to the Detection/Camera screen in your app

#### Step 2: See the Toggle Button (Top of Screen)
```
┌─────────────────────────────────┐
│ ┌─────────────┬───────────────┐ │
│ │   Rifles    │  Any Object   │ │  ← Click to toggle
│ └─────────────┴───────────────┘ │
│                                 │
│     📷 Camera Preview           │
│                                 │
│      🖼️  📷                      │  ← Buttons at bottom
└─────────────────────────────────┘
```

#### Step 3: Select Detection Mode
- **Rifles Mode** (Default) 
  - Detects your trained rifle classes
  - Shows rifle classification results

- **Any Object Mode** 
  - Detects common objects like:
    - 🍎 Apple, 🍊 Orange, 🍌 Banana
    - 🚗 Car, 🐕 Dog, 👤 Person
    - 📱 Phone, 🪑 Chair, 🍽️ Cup
    - ... and 1000+ more objects!

#### Step 4: Capture an Image
- Tap 📷 button to take a photo from camera
- OR tap 🖼️ button to pick from gallery

#### Step 5: View Results
```
┌────────────────────────────────┐
│  Rifle Detection Results       │
├────────────────────────────────┤
│                                │
│ ┌─────────────────────────────┐│
│ │ Top Match                    ││
│ │ AK-47                        ││
│ │ Confidence: 94.2%            ││
│ │ ▓▓▓▓▓▓▓▓░░ 94.2%            ││
│ └─────────────────────────────┘│
│                                │
│ Other Candidates:              │
│ • M16 - 87.5%                  │
│ • Sniper Rifle - 82.1%         │
│                                │
│ [Close]                        │
└────────────────────────────────┘
```

### 📊 Key Features:

✅ **Real-time Detection** - Instant results from camera
✅ **Gallery Support** - Pick images from your phone
✅ **Confidence Scores** - See how confident the detection is
✅ **Multiple Results** - See top candidates
✅ **History Tracking** - All detections saved to history
✅ **Color Coding**:
   - 🟢 Green (90%+) - Excellent confidence
   - 🟡 Orange (70-89%) - Good confidence
   - 🔴 Red (<70%) - Low confidence

### 🚀 Detection Modes Explained:

#### Rifles Mode
Uses your custom-trained TFLite model
- Only recognizes rifle classes you trained on
- High accuracy for rifles
- Faster processing

#### Any Object Mode  
Uses Google ML Kit Object Detection
- Recognizes 1000+ common objects
- Works for: fruits, animals, vehicles, people, etc.
- Good for general purpose detection

### 💡 Tips:
- Good lighting helps detection accuracy
- Center the object in the frame
- Works best with clear, unobstructed views
- Both camera and gallery images work equally well

---

**Example Use Cases:**

🔫 **Rifles Mode**
- Military/tactical training
- Rifle identification
- Weapons classification

🍎 **Any Object Mode**
- Identify fruits and vegetables
- Detect people in a scene
- Recognize household items
- Wildlife identification
- Vehicle detection
