import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:ant_budget/app/router/app_routes.dart';
import 'package:ant_budget/app/shell/app_shell.dart';
import 'package:ant_budget/features/budget/presentation/screens/budget_screen.dart';
import 'package:ant_budget/features/categories/presentation/screens/categories_screen.dart';
import 'package:ant_budget/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:ant_budget/features/debts/presentation/screens/debts_screen.dart';
import 'package:ant_budget/features/receipt_scan/presentation/screens/receipt_capture_screen.dart';
import 'package:ant_budget/features/receipt_scan/presentation/screens/receipt_review_screen.dart';
import 'package:ant_budget/features/reports/presentation/screens/reports_screen.dart';
import 'package:ant_budget/features/settings/presentation/screens/settings_screen.dart';
import 'package:ant_budget/features/transactions/domain/entities/transaction.dart';
import 'package:ant_budget/features/transactions/presentation/screens/transaction_form_screen.dart';
import 'package:ant_budget/features/transactions/presentation/screens/transactions_screen.dart';

part 'app_router.g.dart';

/// The application's [GoRouter] configuration.
///
/// The four main tabs live inside a [ShellRoute] so the bottom bar survives tab
/// switches. Secondary screens and creation/scanning flows sit outside it.
@riverpod
GoRouter appRouter(Ref ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.dashboard,
    routes: [
      ShellRoute(
        builder: (context, state, child) =>
            AppShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            builder: (_, _) => const DashboardScreen(),
          ),
          GoRoute(
            path: AppRoutes.transactions,
            builder: (_, _) => const TransactionsScreen(),
          ),
          GoRoute(
            path: AppRoutes.budget,
            builder: (_, _) => const BudgetScreen(),
          ),
          GoRoute(
            path: AppRoutes.reports,
            builder: (_, _) => const ReportsScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.addTransaction,
        builder: (_, _) => const TransactionFormScreen(),
      ),
      GoRoute(
        path: AppRoutes.editTransaction,
        redirect: (context, state) {
          if (state.extra is! Transaction) return AppRoutes.transactions;
          return null;
        },
        builder: (context, state) =>
            TransactionFormScreen(initial: state.extra as Transaction),
      ),
      GoRoute(
        path: AppRoutes.scan,
        builder: (_, _) => const ReceiptCaptureScreen(),
      ),
      GoRoute(
        path: AppRoutes.receiptReview,
        redirect: (context, state) {
          if (state.extra is! String || (state.extra as String).isEmpty) {
            return AppRoutes.scan;
          }
          return null;
        },
        builder: (context, state) =>
            ReceiptReviewScreen(imagePath: state.extra as String),
      ),
      GoRoute(
        path: AppRoutes.categories,
        builder: (_, _) => const CategoriesScreen(),
      ),
      GoRoute(path: AppRoutes.debts, builder: (_, _) => const DebtsScreen()),
      GoRoute(
        path: AppRoutes.settings,
        builder: (_, _) => const SettingsScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}
