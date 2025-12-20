import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/classifier_provider.dart';
import '../providers/history_provider.dart';
import '../models/history_item.dart';
import '../models/rifle_class.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class DetectionScreen extends StatefulWidget {
  const DetectionScreen({super.key});

  @override
  State<DetectionScreen> createState() => _DetectionScreenState();
}

class _DetectionScreenState extends State<DetectionScreen>
    with WidgetsBindingObserver {
  CameraController? _cameraController;
  late List<CameraDescription> cameras;
  bool _isCameraInitialized = false;
  bool _isClassifying = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      cameras = await availableCameras();
      if (cameras.isNotEmpty) {
        _cameraController = CameraController(
          cameras[0],
          ResolutionPreset.high,
        );
        await _cameraController!.initialize();
        setState(() {
          _isCameraInitialized = true;
        });
      }
    } catch (e) {
      print('Error initializing camera: $e');
    }
  }

  Future<void> _captureAndClassify() async {
    if (!_isCameraInitialized || _cameraController == null) return;

    try {
      setState(() => _isClassifying = true);
      final classifier =
          context.read<SniperRifleModelsProvider>();
      final historyProvider = context.read<HistoryProvider>();

      final XFile picture = await _cameraController!.takePicture();
      final File imageFile = File(picture.path);

      final results = await classifier.classifyFile(imageFile);

      final savedImageFile = await classifier.saveImageToAppDir(imageFile);

      // Save to history regardless of confidence
      if (results.isNotEmpty) {
        final topResult = results.first;
        final label = topResult['label'] ?? 'Unknown';
        // Only map to rifle class if using rifle detection
        final mappedClassName = classifier.useRifleDetection
            ? getRifleClass(label).name
            : label;
        
        final historyItem = HistoryItem(
          label: mappedClassName,
          confidence: topResult['confidence'] ?? 0.0,
          imagePath: savedImageFile.path,
          timestamp: DateTime.now().millisecondsSinceEpoch,
        );

        await historyProvider.add(historyItem);
      }

      setState(() {
        _isClassifying = false;
      });

      _showResultsDialog(results, classifier.useRifleDetection);
    } catch (e) {
      setState(() => _isClassifying = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final classifier =
          context.read<SniperRifleModelsProvider>();
      final historyProvider = context.read<HistoryProvider>();

      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);

      if (image != null) {
        setState(() => _isClassifying = true);

        final File imageFile = File(image.path);

        final results = await classifier.classifyFile(imageFile);

        final savedImageFile = await classifier.saveImageToAppDir(imageFile);

        // Save to history regardless of confidence
        if (results.isNotEmpty) {
          final topResult = results.first;
          final label = topResult['label'] ?? 'Unknown';
          // Only map to rifle class if using rifle detection
          final mappedClassName = classifier.useRifleDetection
              ? getRifleClass(label).name
              : label;
          
          final historyItem = HistoryItem(
            label: mappedClassName,
            confidence: topResult['confidence'] ?? 0.0,
            imagePath: savedImageFile.path,
            timestamp: DateTime.now().millisecondsSinceEpoch,
          );

          await historyProvider.add(historyItem);
        }

        setState(() {
          _isClassifying = false;
        });

        _showResultsDialog(results, classifier.useRifleDetection);
      }
    } catch (e) {
      setState(() => _isClassifying = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking image: $e')),
        );
      }
    }
  }

  void _showResultsDialog(List<Map<String, dynamic>> results, bool isRifleDetection) {
    // Get the top result
    final topResult = results.isNotEmpty ? results.first : null;
    final confidence = topResult != null ? (topResult['confidence'] ?? 0) as double : 0;
    final displayConfidence = confidence > 1.0 ? confidence : confidence * 100;
    
    // Get proper label - map to rifle class only if in rifle mode
    final topResultLabel = topResult != null 
        ? (isRifleDetection 
            ? getRifleClass(topResult['label'] ?? 'Unknown').name
            : (topResult['label'] ?? 'Unknown'))
        : 'Unknown';
    
    // Filter results with confidence > 70% and show top 5
    final filteredResults = results
        .where((r) {
          final conf = (r['confidence'] ?? 0) as double;
          final c = conf > 1.0 ? conf : conf * 100;
          return c >= 70;
        })
        .take(5)
        .toList();
    
    // If no results meet threshold, show all top 3 anyway
    final displayResults = filteredResults.isEmpty ? results.take(3).toList() : filteredResults;
    
    // Determine color based on top result confidence
    Color topConfColor = Colors.grey;
    if (displayConfidence >= 90) {
      topConfColor = Colors.green;
    } else if (displayConfidence >= 80) {
      topConfColor = const Color(0xFF5dd167);
    } else if (displayConfidence >= 70) {
      topConfColor = Colors.orange;
    } else {
      topConfColor = Colors.red;
    }
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2a2a2a),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isRifleDetection ? 'Rifle Detection Results' : 'Object Detection Results',
              style: const TextStyle(color: Color(0xFF5dd167), fontSize: 18),
            ),
            if (topResult != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1a1a1a),
                  border: Border.all(color: topConfColor, width: 2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Top Match',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      topResultLabel,
                      style: TextStyle(
                        color: topConfColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 24,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Confidence:',
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                        Text(
                          '${displayConfidence.toStringAsFixed(1)}%',
                          style: TextStyle(
                            color: topConfColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: displayConfidence / 100,
                        minHeight: 8,
                        backgroundColor: Colors.grey[800],
                        valueColor: AlwaysStoppedAnimation<Color>(topConfColor),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        content: displayResults.length <= 1
            ? null
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Other Candidates',
                      style: TextStyle(
                        color: Color(0xFF5dd167),
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: displayResults.length > 1 
                          ? displayResults.length - 1 
                          : displayResults.length,
                      itemBuilder: (context, index) {
                        final actualIndex = displayResults.length > 1 ? index + 1 : index;
                        final result = displayResults[actualIndex];
                        final conf = (result['confidence'] ?? 0) as double;
                        final dispConf = conf > 1.0 ? conf : conf * 100;
                        final resultLabel = isRifleDetection
                            ? getRifleClass(result['label'] ?? 'Unknown').name
                            : (result['label'] ?? 'Unknown');
                        
                        Color confColor = Colors.grey;
                        if (dispConf >= 90) {
                          confColor = Colors.green;
                        } else if (dispConf >= 80) {
                          confColor = const Color(0xFF5dd167);
                        } else if (dispConf >= 70) {
                          confColor = Colors.orange;
                        }
                        
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              border: Border.all(color: confColor),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        resultLabel,
                                        style: TextStyle(
                                          color: confColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Text(
                                      '${dispConf.toStringAsFixed(1)}%',
                                      style: TextStyle(
                                        color: confColor,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: dispConf / 100,
                                    minHeight: 4,
                                    backgroundColor: Colors.grey[800],
                                    valueColor: AlwaysStoppedAnimation<Color>(confColor),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(color: Color(0xFF5dd167)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1a1a1a),
      body: _isCameraInitialized
          ? Stack(
              children: [
                CameraPreview(_cameraController!),
                if (_isClassifying)
                  Container(
                    color: Colors.black54,
                    child: const Center(
                      child: CircularProgressIndicator(
                        valueColor:
                            AlwaysStoppedAnimation<Color>(Color(0xFF5dd167)),
                      ),
                    ),
                  ),
                // Detection Mode Toggle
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
                Positioned(
                  bottom: 30,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      FloatingActionButton(
                        onPressed: _pickImageFromGallery,
                        backgroundColor: const Color(0xFF5dd167),
                        child: const Icon(Icons.image, color: Colors.black),
                      ),
                      FloatingActionButton(
                        onPressed: _isClassifying ? null : _captureAndClassify,
                        backgroundColor: _isClassifying
                            ? Colors.grey
                            : const Color(0xFF5dd167),
                        child: Icon(
                          Icons.camera_alt,
                          color: _isClassifying ? Colors.grey : Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            )
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(
                    valueColor:
                        AlwaysStoppedAnimation<Color>(Color(0xFF5dd167)),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Initializing camera...',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
    );
  }
}
