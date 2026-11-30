import 'package:de9de9_charge/core/di/injector.dart';
import 'package:de9de9_charge/core/l10n/app_strings.dart';
import 'package:de9de9_charge/core/location/location_service.dart';
import 'package:de9de9_charge/core/routing/app_routes.dart';
import 'package:de9de9_charge/core/theme/app_theme.dart';
import 'package:de9de9_charge/features/visit/presentation/cubit/scan_cubit.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
  );

  @override
  void initState() {
    super.initState();
    // Refresh the position in the background for the scan's GPS stamp.
    sl<LocationService>().warmUp();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw != null && raw.trim().isNotEmpty) {
        context.read<ScanCubit>().onDetected(raw);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ScanCubit, ScanState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        switch (state.status) {
          case ScanStatus.resolving:
            HapticFeedback.mediumImpact();
          case ScanStatus.found:
            context.pushReplacement(AppRoutes.visit, extra: state.visit);
          case ScanStatus.failure:
            HapticFeedback.heavyImpact();
          case ScanStatus.scanning:
            break;
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          foregroundColor: Colors.white,
          // The camera is black in both modes.
          systemOverlayStyle: AppTheme.systemBarsOverCamera,
          title: const Text(
            AppStrings.scanTitle,
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
          actions: [_TorchButton(controller: _controller)],
        ),
        body: Stack(
          fit: StackFit.expand,
          children: [
            MobileScanner(
              controller: _controller,
              onDetect: _onDetect,
              errorBuilder: (context, error) => _CameraError(error: error),
            ),
            const _Viewfinder(),
            const Align(
              alignment: Alignment.bottomCenter,
              child: _StatusPanel(),
            ),
          ],
        ),
      ),
    );
  }
}

class _TorchButton extends StatelessWidget {
  const _TorchButton({required this.controller});
  final MobileScannerController controller;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, state, _) {
        if (state.torchState == TorchState.unavailable) {
          return const SizedBox.shrink();
        }
        final on = state.torchState == TorchState.on;
        return IconButton(
          onPressed: controller.toggleTorch,
          icon: Icon(
            on ? LucideIcons.flashlight : LucideIcons.flashlightOff,
            color: Colors.white,
          ),
        );
      },
    );
  }
}

/// A square window over a dimmed camera.
class _Viewfinder extends StatelessWidget {
  const _Viewfinder();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = constraints.biggest.shortestSide * 0.7;
        return Stack(
          children: [
            ColorFiltered(
              colorFilter: const ColorFilter.mode(
                Colors.black54,
                BlendMode.srcOut,
              ),
              child: Stack(
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      color: Colors.transparent,
                      backgroundBlendMode: BlendMode.dstOut,
                    ),
                  ),
                  Center(
                    child: Container(
                      width: side,
                      height: side,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Center(
              child: Container(
                width: side,
                height: side,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.primary, width: 4),
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// What the scan is doing, at the bottom of the camera.
class _StatusPanel extends StatelessWidget {
  const _StatusPanel();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return BlocBuilder<ScanCubit, ScanState>(
      builder: (context, state) {
        final cubit = context.read<ScanCubit>();
        final Widget content = switch (state.status) {
          ScanStatus.scanning => Text(
            AppStrings.scanHint,
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge,
          ),
          ScanStatus.resolving || ScanStatus.found => const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
              SizedBox(width: 14),
              Flexible(child: Text(AppStrings.scanLoading)),
            ],
          ),
          ScanStatus.failure => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                LucideIcons.circleAlert,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 8),
              Text(
                state.failure!.message,
                textAlign: TextAlign.center,
                style: textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              if (state.failure!.isTransient) ...[
                FilledButton.icon(
                  onPressed: cubit.retry,
                  icon: const Icon(LucideIcons.refreshCw),
                  label: const Text(AppStrings.retry),
                ),
                const SizedBox(height: 8),
              ],
              OutlinedButton.icon(
                onPressed: cubit.rescan,
                icon: const Icon(LucideIcons.scanQrCode),
                label: const Text(AppStrings.scanAgain),
              ),
            ],
          ),
        };
        return SafeArea(
          minimum: const EdgeInsets.all(16),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: AnimatedSize(
              duration: const Duration(milliseconds: 200),
              child: content,
            ),
          ),
        );
      },
    );
  }
}

class _CameraError extends StatelessWidget {
  const _CameraError({required this.error});
  final MobileScannerException error;

  @override
  Widget build(BuildContext context) {
    final denied = error.errorCode == MobileScannerErrorCode.permissionDenied;
    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                denied ? LucideIcons.cameraOff : LucideIcons.videoOff,
                color: Colors.white,
                size: 56,
              ),
              const SizedBox(height: 16),
              Text(
                denied ? AppStrings.cameraDenied : AppStrings.cameraUnavailable,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
