import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:flutter/services.dart';
import 'dart:async';

late List<CameraDescription> cameras;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  cameras = await availableCameras();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: FaceDetectorScreen(),
    );
  }
}

class FaceDetectorScreen extends StatefulWidget {
  const FaceDetectorScreen({super.key});

  @override
  State<FaceDetectorScreen> createState() => _FaceDetectorScreenState();
}

class _FaceDetectorScreenState extends State<FaceDetectorScreen> {
  CameraController? cameraFeed;
  FaceDetector? faceDetector;
  bool isBusy = false;
  bool isSmiling = false;
  Timer? timer;
  String statusText = 'Initializing...';

  @override
  void initState() {
    super.initState();
    // Initialize camera
    _initCamera();
    _initDetector();
    _startTimer();
  }

  Future<void> _initCamera() async {
    final frontCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );
    cameraFeed = CameraController(
      frontCamera,
      ResolutionPreset.medium,
      enableAudio: false,
    );
    await cameraFeed!.initialize();
    await cameraFeed!.startImageStream(_processImage);
    if (mounted) {
      setState(() {
        statusText = 'Status: Not Smiling';
      });
    }
  }

  void _initDetector() {
    faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        enableClassification: true,
        performanceMode: FaceDetectorMode.accurate,
      ),
    );
  }

  void _startTimer() {
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!isSmiling) {
        _alarm();
      }
    });
  }

  void _alarm() {
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.vibrate();
  }

  Future<void> _processImage(CameraImage image) async {
    if (isBusy) return;
    isBusy = true;

    // Check for smile
    try {
      final inputImage = _inputImageFromCameraImage(image);
      final faces = await faceDetector!.processImage(inputImage);

      if (faces.isNotEmpty) {
        final face = faces.first;
        final smileScore = face.smilingProbability;
        if (smileScore != null) {
          final isHealthySmile = smileScore >= 0.3;
          if (isHealthySmile != isSmiling) {
            setState(() {
              isSmiling = isHealthySmile;
              statusText =
                  isHealthySmile ? 'Status: Smiling!' : 'Status: Not Smiling';
            });
          }
        }
      } else {
        if (isSmiling) {
          setState(() {
            isSmiling = false;
            statusText = 'Status: Not Smiling';
          });
        }
      }
    } catch (e) {
      // Handle errors
    } finally {
      isBusy = false;
    }
  }

  InputImage _inputImageFromCameraImage(CameraImage image) {
    final isFrontCamera =
        cameraFeed!.description.lensDirection == CameraLensDirection.front;
    InputImageRotation rotation;
    Size size;
    if (isFrontCamera) {
      rotation = InputImageRotation.rotation270deg;
      size = Size(image.height.toDouble(), image.width.toDouble());
    } else {
      final sensorOrientation = cameraFeed!.description.sensorOrientation;
      switch (sensorOrientation) {
        case 90:
          rotation = InputImageRotation.rotation90deg;
          break;
        case 180:
          rotation = InputImageRotation.rotation180deg;
          break;
        case 270:
          rotation = InputImageRotation.rotation270deg;
          break;
        default:
          rotation = InputImageRotation.rotation0deg;
          break;
      }
      size = Size(image.width.toDouble(), image.height.toDouble());
    }
    final metadata = InputImageMetadata(
      size: size,
      rotation: rotation,
      format: InputImageFormat.yuv420,
      bytesPerRow: image.planes[0].bytesPerRow,
    );

    return InputImage.fromBytes(
      bytes: image.planes[0].bytes,
      metadata: metadata,
    );
  }

  @override
  void dispose() {
    cameraFeed?.dispose();
    faceDetector?.close();
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (cameraFeed == null || !cameraFeed!.value.isInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          CameraPreview(cameraFeed!),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(20),
              color: Colors.black.withOpacity(0.7),
              child: Text(
                statusText,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
