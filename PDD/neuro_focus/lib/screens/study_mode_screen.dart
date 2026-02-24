import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:provider/provider.dart';
import 'package:google_mlkit_face_mesh/google_mlkit_face_mesh.dart';
import '../services/ai_service.dart';
import 'dart:async';
import '../widgets/face_mesh_painter.dart';
import '../utils/image_utils.dart';

class StudyModeScreen extends StatefulWidget {
  const StudyModeScreen({super.key});

  @override
  State<StudyModeScreen> createState() => _StudyModeScreenState();
}

class _StudyModeScreenState extends State<StudyModeScreen> {
  CameraController? _cameraController;
  Timer? _timer;
  int _secondsElapsed = 0;
  int _secondsToBreak = 1500; // 25 mins base
  bool _isCameraReady = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _startTimer();
  }

  void _initializeCamera() async {
    final cameras = await availableCameras();
    final frontCamera = cameras.firstWhere((c) => c.lensDirection == CameraLensDirection.front);

    _cameraController = CameraController(
      frontCamera,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.nv21, // Better for ML processing
    );

    await _cameraController!.initialize();
    if (!mounted) return;

    setState(() {
      _isCameraReady = true;
    });

    _cameraController!.startImageStream((CameraImage image) {
      _processCameraImage(image);
    });
  }

  void _processCameraImage(CameraImage image) {
    if (!mounted || _cameraController == null) return;
    
    final ai = Provider.of<AIService>(context, listen: false);
    
    // In actual implementation, you'd use a utility to convert CameraImage to InputImage
    final inputImage = ImageUtils.convertCameraImage(image, _cameraController!.description);
    if (inputImage != null) {
      ai.processImage(inputImage);
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      
      final ai = Provider.of<AIService>(context, listen: false);
      
      setState(() {
        _secondsElapsed++;
        
        // Adaptive Logic: Decrease time to break faster if fatigued
        double fatigueMultiplier = 1.0;
        if (ai.fatigueScore > 70) {
          fatigueMultiplier = 2.0; // Break comes twice as fast
        } else if (ai.fatigueScore > 40) {
          fatigueMultiplier = 1.5;
        }
        
        // This is a simplified adaptive timer visualization
        // Real logic would adjust the scheduled break notification
        if (_secondsToBreak > 0) {
          _secondsToBreak = (_secondsToBreak - (1 * fatigueMultiplier)).toInt();
        }
      });
      
      if (_secondsToBreak <= 0) {
        _showBreakDialog();
        _timer?.cancel();
      }
    });
  }

  void _showBreakDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('💡 Break Recommended'),
        content: const Text('Our AI detected significant fatigue. Take a 5-minute break to recharge.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('DISMISS'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Start break timer...
            },
            child: const Text('START BREAK'),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final mins = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return "$mins:$secs";
  }

  @override
  void dispose() {
    _timer?.cancel();
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ai = Provider.of<AIService>(context);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Camera Preview
          if (_isCameraReady)
            Center(
              child: AspectRatio(
                aspectRatio: _cameraController!.value.aspectRatio,
                child: CameraPreview(_cameraController!),
              ),
            )
          else
            const Center(child: CircularProgressIndicator()),

          // Overlay Box / Face Indicator
          Center(
            child: CustomPaint(
              size: const Size(250, 350),
              painter: FaceMeshPainter(borderColor: ai.statusColor),
            ),
          ),

          // Top Info Bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          "Focus: ${_formatTime(_secondsElapsed)}",
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: ai.statusColor.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Text(
                          "Next Break: ${_formatTime(_secondsToBreak)}",
                          style: TextStyle(color: ai.statusColor, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  _buildStopButton(),
                ],
              ),
            ),
          ),

          // Bottom Stats Overlay
          Align(
            alignment: Alignment.bottomCenter,
            child: _buildBottomStats(ai),
          ),
        ],
      ),
    );
  }

  Widget _buildStopButton() {
    return GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: const BoxDecoration(
          color: Colors.redAccent,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.stop, color: Colors.white),
      ),
    );
  }

  Widget _buildBottomStats(AIService ai) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMiniStat('FATIGUE', '${ai.fatigueScore.toInt()}%', ai.statusColor),
              _buildMiniStat('BLINK', '${ai.blinkCount}', Colors.blue),
              _buildMiniStat('STABILITY', '${ai.headStability.toInt()}%', Colors.orange),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            ai.status == "Fatigued" ? "⚠️ TIME FOR A BREAK!" : "OPTIMAL FOCUS MAINTAINED",
            style: TextStyle(
              color: ai.statusColor,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10)),
      ],
    );
  }
}
