import 'package:flutter/material.dart';

import 'mobile_scanner/mobile_scanner_service.dart';

void main() {
  runApp(
    const MaterialApp(
    
      debugShowCheckedModeBanner: false,
      home: MobileScannerView(),
    ),
  );
}

class MobileScannerView extends StatefulWidget {
  const MobileScannerView({super.key});

  @override
  State<MobileScannerView> createState() => _MobileScannerViewState();
}

class _MobileScannerViewState extends State<MobileScannerView> {
  String scannedValue = '';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mobile Scanner POC')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) => MobileScannerService(
                          onScanSuccess:
                              (scannedValue) => getScannedValue(scannedValue),
                        ),
                  ),
                );
              },
              child: const Text('Start Scanning'),
            ),
        
            Text(
              'Scanned Value: $scannedValue',
              style: const TextStyle(fontSize: 20, color: Colors.black),
            ),
          ],
        ),
      ),
    );
  }

  void getScannedValue(String scannedValue) {
    setState(() {
      this.scannedValue = scannedValue;
    });
  }
}
