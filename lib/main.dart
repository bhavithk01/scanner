import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

void main() {
  // Ensure Flutter widgets are initialized before running the app
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mobile Scanner Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      // Set the BarcodeScannerScreen as the home screen
      home: const BarcodeScannerScreen(),
    );
  }
}

class BarcodeScannerScreen extends StatefulWidget {
  const BarcodeScannerScreen({super.key});

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> {
  // 1. Controller for camera management
  late MobileScannerController controller;
  // State to hold the scanned result
  String? barcodeResult;
  // Flag to prevent continuous detection
  bool isScanning = true;

  @override
  void initState() {
    super.initState();
    // Initialize the controller
    controller = MobileScannerController(
      // Optimize for single detection.
      detectionSpeed: DetectionSpeed.noDuplicates,
      torchEnabled: false,
    );
    // You can optionally start the controller here, but MobileScanner widget
    // will also handle the start implicitly.
    // controller.start();
  }

  @override
  void dispose() {
    // 3. Crucial: Dispose the controller when the screen is closed
    controller.dispose();
    super.dispose();
  }

  // Function to restart the scanner
  void _restartScanner() {
    setState(() {
      barcodeResult = null;
      isScanning = true;
    });
    // Restart the camera feed
    controller.start();
    // You can also reset the torch state if needed:
    // controller.toggleTorch(off: true);
  }

  // Function to handle the detection event
  void _onBarcodeDetect(BarcodeCapture capture) {
    // Check if we are currently scanning and a code was detected
    if (isScanning && capture.barcodes.isNotEmpty) {
      final String code = capture.barcodes.first.rawValue ?? 'No Data';

      // **ACTION: Stop/Pause the scanner**
      controller.stop();

      // Update the UI state
      setState(() {
        barcodeResult = code;
        isScanning = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mobile Scanner Demo'),
        actions: [
          // Button to toggle flashlight
          IconButton(
            icon: ValueListenableBuilder(
              valueListenable: controller.torchState,
              builder: (context, state, child) {
                if (state == TorchState.off) {
                  return const Icon(Icons.flash_off, color: Colors.grey);
                }
                return const Icon(Icons.flash_on, color: Colors.yellow);
              },
            ),
            onPressed: () => controller.toggleTorch(),
          ),
          // Button to reset and restart the scanner
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _restartScanner,
          ),
        ],
      ),
      body: Column(
        children: [
          // 2. MobileScanner Widget View
          Expanded(
            flex: 2,
            child: MobileScanner(
              controller: controller, // Pass the controller
              onDetect: _onBarcodeDetect, // Use the separate handler function
              // Optional: Add an error builder for better UX
              errorBuilder: (context, error, child) {
                return const Center(
                  child: Text('Error initializing camera!', style: TextStyle(color: Colors.red)),
                );
              },
            ),
          ),

          // Display Area
          Expanded(
            flex: 1,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Scanned Result:',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    // Display the result
                    SelectableText(
                      barcodeResult ?? 'Point your camera at a code...',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: barcodeResult != null ? 22 : 16,
                        color: barcodeResult != null ? Colors.green.shade700 : Colors.grey,
                        fontWeight: barcodeResult != null ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}