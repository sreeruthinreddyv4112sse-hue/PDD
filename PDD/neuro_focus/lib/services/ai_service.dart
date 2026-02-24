import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_mesh/google_mlkit_face_mesh.dart';

class AIService extends ChangeNotifier {
  final FaceMeshDetector _meshDetector = FaceMeshDetector(
    option: FaceMeshDetectorOptions.faceMesh,
  );

  bool _isProcessing = false;
  double _fatigueScore = 0.0;
  int _blinkCount = 0;
  double _headStability = 100.0;
  
  // Fatigue status
  String _status = "Alert";
  Color _statusColor = Colors.green;

  // Landmarks indices for EAR (simplified)
  // Left eye: 33, 160, 158, 133, 153, 144
  // Right eye: 362, 385, 387, 263, 373, 380
  
  double get fatigueScore => _fatigueScore;
  int get blinkCount => _blinkCount;
  double get headStability => _headStability;
  String get status => _status;
  Color get statusColor => _statusColor;

  Future<void> processImage(InputImage inputImage) async {
    if (_isProcessing) return;
    _isProcessing = true;

    try {
      final List<FaceMesh> meshes = await _meshDetector.processImage(inputImage);
      
      if (meshes.isNotEmpty) {
        final mesh = meshes.first;
        _analyzeFatigue(mesh);
      } else {
        _headStability = max(0, _headStability - 2);
      }
    } catch (e) {
      debugPrint("Error processing face mesh: $e");
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  void _analyzeFatigue(FaceMesh mesh) {
    // EAR Calculation
    double leftEAR = _calculateEAR(mesh.points, [33, 160, 158, 133, 153, 144]);
    double rightEAR = _calculateEAR(mesh.points, [362, 385, 387, 263, 373, 380]);
    double avgEAR = (leftEAR + rightEAR) / 2;

    // Detect blink (EAR < 0.2 usually means eye is closed)
    if (avgEAR < 0.2) {
      _blinkCount++;
      // If eye closed for long, increase fatigue score
      _fatigueScore = min(100, _fatigueScore + 5);
    } else {
      _fatigueScore = max(0, _fatigueScore - 0.1);
    }

    // Head Pose (Simplified logic using nose/eye relative positions)
    _calculateHeadPose(mesh.points);

    // Update status based on score
    if (_fatigueScore < 30) {
      _status = "Alert";
      _statusColor = Colors.green;
    } else if (_fatigueScore < 70) {
      _status = "Moderate";
      _statusColor = Colors.yellow;
    } else {
      _status = "Fatigued";
      _statusColor = Colors.red;
    }
  }

  double _calculateEAR(List<FaceMeshPoint> points, List<int> indices) {
    // Basic EAR calculation logic
    // Distance between vertical points / distance between horizontal points
    try {
      final p1 = points[indices[0]];
      final p2 = points[indices[1]];
      final p3 = points[indices[2]];
      final p4 = points[indices[3]];
      final p5 = points[indices[4]];
      final p6 = points[indices[5]];

      double dist(FaceMeshPoint a, FaceMeshPoint b) {
        return sqrt(pow(a.x - b.x, 2) + pow(a.y - b.y, 2));
      }

      double vertical1 = dist(p2, p6);
      double vertical2 = dist(p3, p5);
      double horizontal = dist(p1, p4);

      return (vertical1 + vertical2) / (2.0 * horizontal);
    } catch (e) {
      return 0.3; // Default open eye
    }
  }

  void _calculateHeadPose(List<FaceMeshPoint> points) {
    // Simplified head drooping detection
    // Compare nose (index 1) y-coordinate with eye y-coordinates
    // If nose is significantly lower than average position, head might be drooping
    // This is a placeholder for a real PnP algorithm
    final nose = points[1];
    final leftEye = points[33];
    final rightEye = points[263];
    
    double eyeCenterY = (leftEye.y + rightEye.y) / 2;
    if (nose.y - eyeCenterY > 50) { // Drooping
      _fatigueScore = min(100, _fatigueScore + 2);
      _headStability = max(0, _headStability - 5);
    } else {
      _headStability = min(100, _headStability + 1);
    }
  }

  @override
  void dispose() {
    _meshDetector.close();
    super.dispose();
  }
}
