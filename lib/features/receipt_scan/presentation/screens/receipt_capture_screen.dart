import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ant_budget/app/router/app_routes.dart';
import 'package:ant_budget/core/error/failure.dart';
import 'package:ant_budget/core/presentation/secondary_app_bar.dart';
import 'package:ant_budget/core/error/result.dart';
import 'package:ant_budget/core/presentation/failure_message.dart';
import 'package:ant_budget/core/values/unit.dart';
import 'package:ant_budget/core/widgets/failure_view.dart';
import 'package:ant_budget/features/receipt_scan/data/providers/camera_providers.dart';
import 'package:ant_budget/features/receipt_scan/domain/services/camera_service.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// Embedded camera used to photograph a receipt.
///
/// The service owns the camera lifecycle; this screen renders its preview.
class ReceiptCaptureScreen extends ConsumerStatefulWidget {
  const ReceiptCaptureScreen({super.key});

  @override
  ConsumerState<ReceiptCaptureScreen> createState() =>
      _ReceiptCaptureScreenState();
}

class _ReceiptCaptureScreenState extends ConsumerState<ReceiptCaptureScreen>
    with WidgetsBindingObserver {
  CameraService? _camera;
  Future<Result<Unit, Failure>>? _initialisation;
  bool _capturing = false;
  bool _showingReview = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _attachCamera(ref.read(cameraServiceProvider), notify: false);
  }

  void _attachCamera(CameraService camera, {bool notify = true}) {
    if (identical(_camera, camera)) return;
    if (notify) {
      setState(() {
        _camera = camera;
        _initialisation = camera.initialize();
      });
      return;
    }
    _camera = camera;
    _initialisation = camera.initialize();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final camera = _camera;
    if (camera == null) return;
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      unawaited(camera.suspend());
    } else if (state == AppLifecycleState.resumed &&
        mounted &&
        !_showingReview) {
      setState(() => _initialisation = camera.initialize());
    }
  }

  Future<void> _capture() async {
    final camera = _camera;
    if (camera == null || _capturing) return;

    setState(() => _capturing = true);
    final result = await camera.takePicture();
    if (!mounted) return;
    setState(() => _capturing = false);

    final failure = result.failureOrNull;
    if (failure != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failureMessageOf(context, failure))),
      );
      return;
    }
    final path = result.valueOrNull;
    if (path != null) await _openReview(path, camera);
  }

  Future<void> _openReview(String path, CameraService camera) async {
    _showingReview = true;
    try {
      await camera.suspend();
      if (!mounted) return;
      await context.push(AppRoutes.receiptReview, extra: path);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.l10n.errorUnknown)));
      }
    } finally {
      _showingReview = false;
      if (mounted) {
        setState(() => _initialisation = camera.initialize());
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _retry() {
    final camera = _camera;
    if (camera != null) {
      setState(() => _initialisation = camera.initialize());
    }
  }

  @override
  Widget build(BuildContext context) {
    // Listening keeps the auto-disposed service alive without reinitialising
    // the camera from `build` on every rebuild.
    ref.listen(cameraServiceProvider, (_, camera) => _attachCamera(camera));
    final camera = _camera;
    if (camera == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: SecondaryAppBar(
        title: context.l10n.scanTitle,
        onBack: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go(AppRoutes.dashboard);
          }
        },
      ),
      body: FutureBuilder<Result<Unit, Failure>>(
        future: _initialisation,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final result = snapshot.data;
          if (result == null) {
            return FailureView(
              error: snapshot.error ?? const UnexpectedFailure(),
              onRetry: _retry,
            );
          }
          return result.fold(
            (failure) => FailureView(error: failure, onRetry: _retry),
            (_) => _Preview(
              service: camera,
              capturing: _capturing,
              onCapture: _capture,
            ),
          );
        },
      ),
    );
  }
}

class _Preview extends ConsumerWidget {
  const _Preview({
    required this.service,
    required this.capturing,
    required this.onCapture,
  });

  final CameraService service;
  final bool capturing;
  final VoidCallback onCapture;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final buildPreview = ref.watch(cameraPreviewBuilderProvider(service));
    return buildPreview(capturing: capturing, onCapture: onCapture);
  }
}
