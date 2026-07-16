import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../core/theme/echo_colors.dart';
import '../../../../core/theme/echo_radii.dart';
import '../../../../core/theme/echo_spacing.dart';
import '../../../../core/theme/echo_typography.dart';
import '../bloc/connection_bloc.dart';

class ConnectScanPage extends StatefulWidget {
  const ConnectScanPage({super.key});

  @override
  State<ConnectScanPage> createState() => _ConnectScanPageState();
}

class _ConnectScanPageState extends State<ConnectScanPage> {
  final _controller = MobileScannerController(detectionSpeed: DetectionSpeed.noDuplicates);
  bool _handled = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    final raw = capture.barcodes.firstOrNull?.rawValue;
    if (raw == null || raw.isEmpty) return;

    _handled = true;
    context.read<ConnectionBloc>().add(ConnectionQrConnectRequested(raw));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ConnectionBloc, ConnectionState>(
      listener: (context, state) {
        if (state is ConnectionConnecting) {
          _handled = true;
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            MobileScanner(controller: _controller, onDetect: _onDetect),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(EchoSpacing.screenH),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => context.pop(),
                          icon: const Icon(LucideIcons.x, color: EchoColors.canvas),
                          style: IconButton.styleFrom(backgroundColor: EchoColors.ink.withValues(alpha: 0.45)),
                        ),
                        const Spacer(),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Container(
                    margin: const EdgeInsets.all(EchoSpacing.screenH),
                    padding: const EdgeInsets.all(EchoSpacing.lg),
                    decoration: BoxDecoration(
                      color: EchoColors.ink.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(EchoRadii.lg),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Scan to connect',
                          style: EchoTypography.title(color: EchoColors.canvas),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: EchoSpacing.xs),
                        Text(
                          'Point at your friend\'s Echo QR code. No search — scan only.',
                          style: EchoTypography.body(color: EchoColors.canvas.withValues(alpha: 0.75)),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: EchoSpacing.xl),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
