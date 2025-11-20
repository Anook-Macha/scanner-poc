import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'widgets/scanner_error_widget.dart';
class MobileScannerService extends StatefulWidget {
  final Function(String) onScanSuccess;

  const MobileScannerService({required this.onScanSuccess, super.key});

  @override
  State<MobileScannerService> createState() => _MobileScannerServiceState();
}

class _MobileScannerServiceState extends State<MobileScannerService> {
  MobileScannerController? controller;

  // A scan window does work on web, but not the overlay to preview the scan
  // window. This is why we disable it here for web examples.
  bool useScanWindow = !kIsWeb;

  bool autoZoom = false;
  bool invertImage = false;
  bool returnImage = false;
  bool isScanCompleted = false; // Prevent consecutive scans

  Size desiredCameraResolution = const Size(1920, 1080);
  DetectionSpeed detectionSpeed = DetectionSpeed.unrestricted;
  int detectionTimeoutMs = 1000;

  bool useBarcodeOverlay = true;
  BoxFit boxFit = BoxFit.contain;
  bool enableLifecycle = false;

  /// Hides the MobileScanner widget while the MobileScannerController is
  /// rebuilding
  bool hideMobileScannerWidget = false;

  List<BarcodeFormat> selectedFormats = [];


  
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  Future<void> dispose() async {
    super.dispose();
    await controller?.dispose();
    controller = null;
  }

  MobileScannerController initController() => MobileScannerController(
        autoStart: false,
        cameraResolution: desiredCameraResolution,
        detectionSpeed: detectionSpeed,
        detectionTimeoutMs: detectionTimeoutMs,
        formats: selectedFormats,
        returnImage: returnImage,
        autoZoom: autoZoom,
      );


  @override
  void initState() {
    super.initState();
    controller = initController();
    _reinitializeController();
  }

  Future<void> _pauseAndRestartScanner(
      MobileScannerController controller) async {
    controller.stop();
    await Future.delayed(
        const Duration(milliseconds: 700)); // Add delay for restart
    isScanCompleted = false;
    setState(() {});
    controller.start();
  }



  Future<void> _reinitializeController() async {
    // Hide the MobileScanner widget temporarily
    setState(() => hideMobileScannerWidget = true);

    // Let the UI settle
    await Future<void>.delayed(const Duration(milliseconds: 300));

    // Dispose of the current controller safely
    await controller?.dispose();
    controller = null;

    // Create a new controller with updated configuration
    controller = initController();

    // Show the scanner again
    setState(() => hideMobileScannerWidget = false);
    await Future<void>.delayed(const Duration(milliseconds: 300));

    // Start scanning again
    await controller?.start();
  }

  // Start the scanner if not running
  Future<void> _startScannerIfNeeded(MobileScannerController controller) async {
    if (!controller.value.isInitialized || !controller.value.isRunning) {
      setState(() {
        controller.start();
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    _startScannerIfNeeded(controller!);
    late final scanWindow = Rect.fromCenter(
      center: MediaQuery.sizeOf(context).center(const Offset(0, -100)),
      width: 300,
      height: 200,
    );

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 10),
            child: TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
              },
              child: Text('Next',
                  style: TextStyle(color: Colors.white, fontSize: 18)),
            ),
          )
        ],
        title: Text(
          'Read Barcode',
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
        centerTitle: false,
      ),
      backgroundColor: Colors.black,
      body: controller == null || hideMobileScannerWidget
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Stack(
              children: [
                MobileScanner(
                    scanWindow: useScanWindow ? scanWindow : null,
                    controller: controller,
                    errorBuilder: (context, error) {
                      return ScannerErrorWidget(error: error);
                    },
                    fit: boxFit,
                    onDetect: (BarcodeCapture capture) {

                      
                      if (isScanCompleted) return; // Prevent further scanning
                      var barcode = capture.barcodes.first;
                      if (barcode.rawValue != null) {
                        String scannedValue = barcode.rawValue!;
                        if (controller != null) {
                          // Mark the scan as completed
                          isScanCompleted = true;
                          setState(() {});

                          _pauseAndRestartScanner(controller!);
                        }
                        widget.onScanSuccess(scannedValue);
                      }
                    }),

                // scanner overlay with opacity
                if (isScanCompleted) Container(color: Colors.white),

                // The scanWindow is not supported on the web.
                if (useScanWindow)
                  ScanWindowOverlay(
                    scanWindow: scanWindow,
                    controller: controller!,
                  ),

                Positioned(
                  bottom: 150,
                  left: 0,
                  right: 0,
                  child: Text(
                   'Align the barcode within the box and hold steady',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ],
            ),
    );
  }
}
