import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:http/http.dart' as http;

class CameraScreen extends StatefulWidget {
  const CameraScreen({Key? key}) : super(key: key);

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _cameraController;
  bool _isProcessing = false;
  String _predictedText = "Waiting for prediction...";
  Timer? _timer;

  // 👇 Update this to your Flask server IP & port
  final String serverUrl = "http://192.168.100.40:5000/predict";

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    final frontCamera = cameras.firstWhere(
      (cam) => cam.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    _cameraController = CameraController(frontCamera, ResolutionPreset.medium,
        enableAudio: false);
    await _cameraController!.initialize();

    if (mounted) {
      setState(() {});
      _startStreaming();
    }
  }

  void _startStreaming() {
    // Capture a frame every 1 second (adjust as needed)
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _captureFrame());
  }

  Future<void> _captureFrame() async {
    if (_cameraController == null || _isProcessing) return;
    _isProcessing = true;

    try {
      final image = await _cameraController!.takePicture();
      final bytes = await File(image.path).readAsBytes();
      final base64Image = base64Encode(bytes);

      final response = await http.post(
        Uri.parse(serverUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'image': base64Image}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final prediction = data['prediction'] ?? "No response";
        final confidence = (data['confidence'] ?? 0.0) * 100;

        setState(() {
          if (prediction == "Collecting frames...") {
            _predictedText = "⏳ Collecting frames...";
          } else if (prediction == "No hand detected") {
            _predictedText = "🙌 No hand detected";
          } else {
            _predictedText =
                "🖐 Prediction: $prediction (${confidence.toStringAsFixed(1)}%)";
          }
        });
      } else {
        setState(() {
          _predictedText = "⚠️ Server Error: ${response.statusCode}";
        });
      }
    } catch (e) {
      setState(() {
        _predictedText = "❌ Error: $e";
      });
    } finally {
      _isProcessing = false;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('HandWave Recognition'),
        backgroundColor: Colors.blueAccent,
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: CameraPreview(_cameraController!),
          ),
          Expanded(
            flex: 1,
            child: Center(
              child: Text(
                _predictedText,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
