import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../services/qr_service.dart';
import '../../services/notification_service.dart';

class QrScreen extends StatefulWidget {
  const QrScreen({super.key});

  @override
  State<QrScreen> createState() => _QrScreenState();
}

class _QrScreenState extends State<QrScreen> {
  String _scanned = 'Belum ada hasil scan';
  bool _isValidScan = false;
  MobileScannerController? _scannerController;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      _scannerController = MobileScannerController();
    }
  }

  @override
  void dispose() {
    _scannerController?.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (capture.barcodes.isEmpty) return;
    final raw = capture.barcodes.first.rawValue ?? '';
    final isValid = QrService.isValidCode(raw);
    setState(() {
      _scanned = raw;
      _isValidScan = isValid;
    });
    if (isValid) {
      final eventId = QrService.parseCode(raw);
      NotificationService.instance.addNotification(
        'QR Check-In Berhasil',
        'Check-in untuk event ID: $eventId berhasil dicatat.',
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✓ Check-in berhasil! Event: $eventId'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('QR Check-In')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('QR Generator',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Tunjukkan QR ini ke scanner untuk check-in.',
              style: TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 12),
          Center(
            child: QrImageView(
              data: QrService.generateCode('EVENT-001'),
              size: 180,
            ),
          ),
          const SizedBox(height: 24),
          const Text('QR Scanner',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Arahkan kamera ke QR code event.',
              style: TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 12),
          if (kIsWeb)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(children: [
                  const Icon(Icons.camera_alt_outlined,
                      size: 48, color: Colors.grey),
                  const SizedBox(height: 12),
                  const Text(
                    'QR Scanner menggunakan kamera.\nFitur ini berjalan penuh di aplikasi Android/iOS.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _scanned = QrService.generateCode('EVENT-001');
                        _isValidScan = true;
                      });
                      NotificationService.instance.addNotification(
                        'QR Check-In Berhasil (Simulasi)',
                        'Check-in berhasil dicatat via simulasi web.',
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('✓ Simulasi check-in berhasil!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    },
                    icon: const Icon(Icons.qr_code_scanner),
                    label: const Text('Simulasi Scan QR'),
                  ),
                ]),
              ),
            )
          else
            SizedBox(
              height: 280,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: MobileScanner(
                  controller: _scannerController,
                  onDetect: _onDetect,
                ),
              ),
            ),
          const SizedBox(height: 16),
          Card(
            color: _isValidScan
                ? Colors.green.shade50
                : Colors.grey.shade50,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                Icon(
                  _isValidScan ? Icons.check_circle : Icons.info_outline,
                  color: _isValidScan ? Colors.green : Colors.grey,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _isValidScan
                        ? 'QR Valid: $_scanned'
                        : _scanned,
                    style: TextStyle(
                      color: _isValidScan ? Colors.green.shade800 : Colors.grey.shade700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}