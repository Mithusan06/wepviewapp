import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nfc_manager/nfc_manager.dart';
import '../../../presentation/theme/brand_theme.dart';

/// NFC Scan Screen - Scans and decodes NFC tags
class NfcScanScreen extends ConsumerStatefulWidget {
  const NfcScanScreen({super.key});

  @override
  ConsumerState<NfcScanScreen> createState() => _NfcScanScreenState();
}

class _NfcScanScreenState extends ConsumerState<NfcScanScreen> {
  bool _isScanning = false;
  bool _isNfcAvailable = false;
  String _nfcData = '';
  Map<String, dynamic>? _decodedData;

  @override
  void initState() {
    super.initState();
    _checkNfcAvailability();
  }

  Future<void> _checkNfcAvailability() async {
    final isAvailable = await NfcManager.instance.isAvailable();
    setState(() {
      _isNfcAvailable = isAvailable;
    });
  }

  Future<void> _startNfcScan() async {
    if (!_isNfcAvailable) {
      _showErrorDialog('NFC is not available on this device');
      return;
    }

    setState(() {
      _isScanning = true;
      _nfcData = '';
      _decodedData = null;
    });

    try {
      await NfcManager.instance.startSession(
        pollingOptions: {
          NfcPollingOption.iso14443,
          NfcPollingOption.iso15693,
        },
        onDiscovered: (NfcTag tag) async {
          try {
            // Convert tag to string to see available data
            final tagString = tag.toString();

            setState(() {
              _nfcData = 'NFC Tag detected:\n$tagString';
              _decodedData = {'raw': tagString};
              _isScanning = false;
            });

            await NfcManager.instance.stopSession();
          } catch (e) {
            setState(() {
              _nfcData = 'Error reading NFC tag: $e';
              _isScanning = false;
            });
            await NfcManager.instance.stopSession();
          }
        },
      );
    } catch (e) {
      setState(() {
        _isScanning = false;
      });
      _showErrorDialog('Error: $e');
    }
  }

  String _decodeNdefPayload(Uint8List payload) {
    try {
      // Skip first 3 bytes (language code prefix) for text records
      if (payload.length > 3) {
        final bytes = payload.sublist(3);
        return utf8.decode(bytes);
      }
      return utf8.decode(payload);
    } catch (e) {
      return payload.toString();
    }
  }

  Map<String, dynamic>? _parseNfcData(String data) {
    try {
      // Try to parse as JSON
      return jsonDecode(data) as Map<String, dynamic>;
    } catch (e) {
      // If not JSON, return as text
      return {'text': data};
    }
  }

  void _stopNfcScan() async {
    await NfcManager.instance.stopSession();
    setState(() {
      _isScanning = false;
    });
  }

  void _showErrorDialog(String message) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Error',
          style: TextStyle(
            fontFamily: BrandTheme.brandFont,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          message,
          style: TextStyle(fontFamily: BrandTheme.brandFont),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'OK',
              style: TextStyle(
                color: BrandTheme.brandBg,
                fontFamily: BrandTheme.brandFont,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: BrandTheme.keyLight,
      child: SafeArea(
        child: _isNfcAvailable
            ? _buildNfcContent()
            : _buildNfcUnavailable(),
      ),
    );
  }

  Widget _buildNfcContent() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmallScreen = constraints.maxHeight < 600;
        final padding = constraints.maxWidth < 400 ? 16.0 : 24.0;

        return SingleChildScrollView(
          padding: EdgeInsets.all(padding),
          child: Column(
            children: [
              SizedBox(height: isSmallScreen ? 20 : 40),

              // NFC Wave Animation
              _buildNfcAnimation(constraints),

              SizedBox(height: isSmallScreen ? 20 : 40),

              // Scan Button
              if (!_isScanning && _nfcData.isEmpty)
                _buildScanButton(),

              // Stop Button
              if (_isScanning)
                _buildStopButton(),

              SizedBox(height: isSmallScreen ? 20 : 40),

              // Decoded Data Display
              if (_decodedData != null && _nfcData.isNotEmpty)
                _buildDecodedData(),

              // Bottom padding to avoid FAB overlap
              const SizedBox(height: 80),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNfcAnimation(BoxConstraints constraints) {
    // Responsive sizing for NFC animation
    final isSmallScreen = constraints.maxWidth < 400;
    final animationSize = isSmallScreen ? 150.0 : 200.0;
    final iconSize = isSmallScreen ? 75.0 : 100.0;

    return Container(
      width: animationSize,
      height: animationSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _isScanning
            ? BrandTheme.brandBg.withValues(alpha: 0.1)
            : BrandTheme.shadowGrey.withValues(alpha: 0.1),
      ),
      child: Center(
        child: Icon(
          Icons.nfc,
          size: iconSize,
          color: _isScanning ? BrandTheme.brandBg : BrandTheme.shadowGrey,
        ),
      ),
    );
  }

  Widget _buildScanButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: _startNfcScan,
        icon: const Icon(Icons.nfc),
        label: const Text('Start NFC Scan'),
        style: ElevatedButton.styleFrom(
          backgroundColor: BrandTheme.brandBg,
          foregroundColor: BrandTheme.keyLight,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
      ),
    );
  }

  Widget _buildStopButton() {
    return Column(
      children: [
        CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(BrandTheme.brandBg),
        ),
        const SizedBox(height: 24),
        Text(
          'Hold your device near an NFC tag...',
          style: TextStyle(
            fontSize: 16,
            color: BrandTheme.shadowGrey,
            fontFamily: BrandTheme.brandFont,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        TextButton(
          onPressed: _stopNfcScan,
          child: Text(
            'Cancel',
            style: TextStyle(
              color: BrandTheme.brandBg,
              fontFamily: BrandTheme.brandFont,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDecodedData() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: BrandTheme.brandBg.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: BrandTheme.brandBg.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 24,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'NFC Data Decoded',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: BrandTheme.keyDark,
                    fontFamily: BrandTheme.brandFont,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Display decoded data
          ..._decodedData!.entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.key.toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: BrandTheme.shadowGrey,
                      fontFamily: BrandTheme.brandFont,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    entry.value.toString(),
                    style: TextStyle(
                      fontSize: 16,
                      color: BrandTheme.keyDark,
                      fontFamily: BrandTheme.brandFont,
                    ),
                    softWrap: true,
                    overflow: TextOverflow.visible,
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 20),

          // Scan Again Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _startNfcScan,
              icon: const Icon(Icons.refresh),
              label: const Text('Scan Again'),
              style: OutlinedButton.styleFrom(
                foregroundColor: BrandTheme.brandBg,
                side: BorderSide(color: BrandTheme.brandBg),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNfcUnavailable() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final padding = constraints.maxWidth < 400 ? 16.0 : 24.0;
        final iconSize = constraints.maxWidth < 400 ? 60.0 : 80.0;

        return Center(
          child: Padding(
            padding: EdgeInsets.all(padding),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.phonelink_off,
                  size: iconSize,
                  color: BrandTheme.shadowGrey,
                ),
                const SizedBox(height: 24),
                Text(
                  'NFC Not Available',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: BrandTheme.keyDark,
                    fontFamily: BrandTheme.brandFont,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'This device does not support NFC or NFC is disabled',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: BrandTheme.shadowGrey,
                    fontFamily: BrandTheme.brandFont,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    NfcManager.instance.stopSession();
    super.dispose();
  }
}
