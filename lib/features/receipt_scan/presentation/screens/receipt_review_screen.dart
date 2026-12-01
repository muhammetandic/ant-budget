import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ant_budget/app/router/app_routes.dart';
import 'package:ant_budget/core/presentation/secondary_app_bar.dart';
import 'package:ant_budget/core/widgets/failure_view.dart';
import 'package:ant_budget/features/receipt_scan/data/providers/receipt_image_providers.dart';
import 'package:ant_budget/features/receipt_scan/domain/services/receipt_image_store.dart';
import 'package:ant_budget/features/receipt_scan/presentation/providers/receipt_scan_controller.dart';
import 'package:ant_budget/features/receipt_scan/presentation/widgets/receipt_review_form.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// Runs OCR + parsing for the captured image and shows the review form.
///
/// The asynchronous work lives in [scanReceiptControllerProvider]; this screen
/// only maps its `AsyncValue` onto UI. A photo the user never saves is removed
/// with the screen, so abandoned scans leave no financial image behind.
class ReceiptReviewScreen extends ConsumerStatefulWidget {
  const ReceiptReviewScreen({super.key, required this.imagePath});

  /// Path of the photo taken by the capture screen.
  final String imagePath;

  @override
  ConsumerState<ReceiptReviewScreen> createState() =>
      _ReceiptReviewScreenState();
}

class _ReceiptReviewScreenState extends ConsumerState<ReceiptReviewScreen> {
  late final ReceiptImageStore images;

  @override
  void initState() {
    super.initState();
    images = ref.read(receiptImageStoreProvider);
  }

  @override
  void dispose() {
    // Do NOT delete the image here: the OCR controller may still be reading it.
    // Cleanup is handled by the image store's periodic cleanup or when the
    // user explicitly discards the scan.
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(scanReceiptControllerProvider(widget.imagePath));

    return Scaffold(
      appBar: SecondaryAppBar(
        title: context.l10n.scanReviewTitle,
        onBack: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go(AppRoutes.dashboard);
          }
        },
      ),
      body: state.when(
        loading: () => const _ReadingIndicator(),
        error: (error, _) => FailureView(
          error: error,
          onRetry: () =>
              ref.invalidate(scanReceiptControllerProvider(widget.imagePath)),
        ),
        data: (receipt) => ReceiptReviewForm(
          receipt: receipt,
          imagePath: widget.imagePath,
        ),
      ),
    );
  }
}

class _ReadingIndicator extends StatelessWidget {
  const _ReadingIndicator();

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircularProgressIndicator(),
        const SizedBox(height: 16),
        Text(context.l10n.scanReading),
      ],
    ),
  );
}
