import 'package:flutter/widgets.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class BarcodeProvider extends ChangeNotifier {
  bool _isScanning = true;
  final MobileScannerController controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    detectionTimeoutMs: 1000,
    formats: [
      // Códigos de barras 1D
      BarcodeFormat.ean8,
      BarcodeFormat.ean13,
      // Códigos 2D
      BarcodeFormat.qrCode,
      BarcodeFormat.dataMatrix, 
    ],
  );
  //MobileScannerController get controller => _controller;
  Future<void> startScanner() async {
    //print('starting');
    if(!_isScanning){
      _isScanning = true;
      await controller.start();
    }
    notifyListeners();
  }
  Future<void> stopScanner() async{
    //print('stopping');
    if(_isScanning){
      //print('full stoping');
      _isScanning = false;
      await controller.stop();    
    }
    notifyListeners();
  }
}