// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get actionAdd => 'Add';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionSave => 'Save';

  @override
  String get actionSeeAll => 'See all';

  @override
  String get actionMore => 'More';

  @override
  String get actionLess => 'Less';

  @override
  String get actionSet => 'Set';

  @override
  String get actionTryAgain => 'Try again';

  @override
  String get navOverview => 'Overview';

  @override
  String get navTransactions => 'Transactions';

  @override
  String get navBudget => 'Budget';

  @override
  String get navCategories => 'Categories';

  @override
  String get navReports => 'Reports';

  @override
  String get navMore => 'More';

  @override
  String get navDebts => 'Debts & Claims';

  @override
  String get dashboardScanTooltip => 'Scan a receipt';

  @override
  String get dashboardRecentTransactions => 'Recent transactions';

  @override
  String get dashboardRemainingBudget => 'Remaining budget';

  @override
  String get dashboardTotalSpending => 'Total spending';

  @override
  String get dashboardBalanceDetails => 'Balance details';

  @override
  String get dashboardSpendingByCategory => 'My spending';

  @override
  String get dashboardByCategoryThisMonth => 'By category this month';

  @override
  String get dashboardNote => 'Quick note';

  @override
  String get dashboardNoteSubtitle => 'End-of-month reminder';

  @override
  String get dashboardRecentSubtitle => 'Your latest movements';

  @override
  String get summaryIncome => 'Income';

  @override
  String get summaryExpenses => 'Expenses';

  @override
  String get summaryBalance => 'Balance';

  @override
  String get transactionsTitle => 'Transactions';

  @override
  String get transactionsAddTooltip => 'Add transaction';

  @override
  String get transactionsEmpty => 'No transactions for this month yet.';

  @override
  String transactionsMonthActivities(String month) {
    return '$month activity';
  }

  @override
  String get dateToday => 'Today';

  @override
  String get dateYesterday => 'Yesterday';

  @override
  String get monthPrevious => 'Previous month';

  @override
  String get monthNext => 'Next month';

  @override
  String get addTransactionTitle => 'Add transaction';

  @override
  String get editTransactionTitle => 'Edit transaction';

  @override
  String get transactionKindExpense => 'Expense';

  @override
  String get transactionKindIncome => 'Income';

  @override
  String fieldAmountWithSymbol(String symbol) {
    return 'Amount ($symbol)';
  }

  @override
  String fieldTotalWithSymbol(String symbol) {
    return 'Total ($symbol)';
  }

  @override
  String get fieldCategory => 'Category';

  @override
  String get fieldDate => 'Date';

  @override
  String get fieldDescriptionOptional => 'Description (optional)';

  @override
  String get fieldMerchant => 'Merchant';

  @override
  String get validationEnterAmount => 'Enter a valid amount';

  @override
  String get validationChooseCategory => 'Choose a category';

  @override
  String get validationEnterMerchant => 'Enter a merchant';

  @override
  String get actionSaveTransaction => 'Save transaction';

  @override
  String get errorEnterAmountAndCategory =>
      'Enter an amount and choose a category.';

  @override
  String get errorEnterValidAmount => 'Enter a valid amount.';

  @override
  String get budgetTitle => 'Budget';

  @override
  String get budgetSetMonthlyLimit => 'Set monthly limit';

  @override
  String get budgetMonthlyBudget => 'Monthly budget';

  @override
  String get budgetNoneSet => 'No budget set for this month.';

  @override
  String get budgetUpdated => 'Budget updated.';

  @override
  String budgetLimitWithSymbol(String symbol) {
    return 'Limit ($symbol)';
  }

  @override
  String budgetOfLimit(String amount) {
    return 'of $amount';
  }

  @override
  String budgetUsedPercent(int value) {
    return '$value% of budget used';
  }

  @override
  String budgetOverBudget(String amount) {
    return 'Over budget by $amount';
  }

  @override
  String budgetLeftNearLimit(String amount) {
    return '$amount left — close to the limit';
  }

  @override
  String budgetLeft(String amount) {
    return '$amount left';
  }

  @override
  String get budgetByCategory => 'Budget by category';

  @override
  String get budgetCategorySubtitle => 'Category limits and spending';

  @override
  String get budgetCategoryAdd => 'Add category budget';

  @override
  String get budgetCategoryEdit => 'Edit category budget';

  @override
  String get budgetCategoryNoneSet => 'No category budget set for this month.';

  @override
  String get budgetCategoryDeleteTitle => 'Delete budget?';

  @override
  String budgetCategoryDeleteConfirm(String name) {
    return 'Delete this month\'s budget for $name?';
  }

  @override
  String get budgetCategoryDeleted => 'Category budget deleted.';

  @override
  String get scanTitle => 'Scan a receipt';

  @override
  String get scanInstruction =>
      'Fit the whole receipt in the frame, then tap the shutter.';

  @override
  String get scanReviewTitle => 'Review receipt';

  @override
  String get scanReading => 'Reading the receipt…';

  @override
  String get transactionUntitled => 'Untitled transaction';

  @override
  String get transactionDeleteTitle => 'Delete transaction?';

  @override
  String transactionDeleteConfirm(String title) {
    return 'Delete $title? This cannot be undone.';
  }

  @override
  String get transactionDeleted => 'Transaction deleted.';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get categoriesEmpty => 'No categories yet.';

  @override
  String get categoriesAddTooltip => 'Add category';

  @override
  String get categoriesTotal => 'Total categories';

  @override
  String get categoriesExpenseCount => 'Expense categories';

  @override
  String get categoriesIncomeCount => 'Income categories';

  @override
  String get categoryNewTitle => 'New category';

  @override
  String get categoryEditTitle => 'Edit category';

  @override
  String get categorySaved => 'Category saved.';

  @override
  String get categoryDeleted => 'Category deleted.';

  @override
  String get fieldCategoryName => 'Name';

  @override
  String get fieldCategoryKind => 'Type';

  @override
  String get fieldCategoryIcon => 'Icon';

  @override
  String get fieldCategoryColor => 'Colour';

  @override
  String get categoryDeleteTitle => 'Delete category?';

  @override
  String categoryDeleteConfirm(String name) {
    return 'Delete $name? This cannot be undone.';
  }

  @override
  String get categoryGroceries => 'Groceries';

  @override
  String get categoryDining => 'Dining out';

  @override
  String get categoryTransport => 'Transport';

  @override
  String get categoryShopping => 'Shopping';

  @override
  String get categoryBills => 'Bills & utilities';

  @override
  String get categoryHealth => 'Health';

  @override
  String get categoryEntertainment => 'Entertainment';

  @override
  String get categorySalary => 'Salary';

  @override
  String get categoryOther => 'Other';

  @override
  String get categoryIconGroceries => 'Groceries';

  @override
  String get categoryIconTransport => 'Transport';

  @override
  String get categoryIconDining => 'Dining';

  @override
  String get categoryIconShopping => 'Shopping';

  @override
  String get categoryIconBills => 'Bills';

  @override
  String get categoryIconHealth => 'Health';

  @override
  String get categoryIconEntertainment => 'Entertainment';

  @override
  String get categoryIconSalary => 'Salary';

  @override
  String get categoryIconHome => 'Home';

  @override
  String get categoryIconEducation => 'Education';

  @override
  String get categoryIconTravel => 'Travel';

  @override
  String get categoryIconPets => 'Pets';

  @override
  String get categoryIconGifts => 'Gifts';

  @override
  String get categoryIconSports => 'Sports';

  @override
  String get categoryIconCoffee => 'Coffee';

  @override
  String get categoryIconCar => 'Car';

  @override
  String get categoryIconPhone => 'Phone';

  @override
  String get categoryIconClothes => 'Clothes';

  @override
  String get categoryIconBeauty => 'Beauty';

  @override
  String get categoryIconChildcare => 'Childcare';

  @override
  String get categoryIconInsurance => 'Insurance';

  @override
  String get categoryIconInvestments => 'Investments';

  @override
  String get categoryIconDonations => 'Donations';

  @override
  String get categoryIconCash => 'Cash';

  @override
  String get categoryIconFuel => 'Fuel';

  @override
  String get categoryIconInternet => 'Internet';

  @override
  String get categoryIconFurniture => 'Furniture';

  @override
  String get categoryIconMusic => 'Music';

  @override
  String get categoryIconTools => 'Tools';

  @override
  String get categoryIconOther => 'Other';

  @override
  String categoryColorOption(int index) {
    return 'Colour $index';
  }

  @override
  String get reportsTitle => 'Reports';

  @override
  String get reportsByCategory => 'Expenses by category';

  @override
  String get reportsByMerchant => 'Expenses by shop';

  @override
  String get reportsNoExpenses => 'No expenses recorded for this month.';

  @override
  String get reportsNoMerchants => 'No expenses recorded with a shop.';

  @override
  String get reportsUnknownCategory => 'Unknown category';

  @override
  String get reportsOther => 'Other';

  @override
  String reportsShare(int value) {
    return '$value%';
  }

  @override
  String reportsTransactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      zero: 'No transactions',
    );
    return '$_temp0';
  }

  @override
  String get errorUnknown => 'Something went wrong. Please try again.';

  @override
  String get errorStorage =>
      'The local database could not complete the operation.';

  @override
  String get errorDevice => 'The device could not complete the operation.';

  @override
  String get errorCameraPermission =>
      'Camera access is required to scan a receipt.';

  @override
  String get errorCameraUnavailable => 'No camera is available on this device.';

  @override
  String get errorCameraCaptureFailed =>
      'The photo could not be captured. Please try again.';

  @override
  String get errorOcrEngineUnavailable =>
      'The text recogniser is no longer available.';

  @override
  String get errorOcrNoText => 'No readable text was found on the receipt.';

  @override
  String get errorOcrFailed =>
      'The receipt could not be read. Please try again.';

  @override
  String get errorParseNoAmount =>
      'No total amount could be found on the receipt.';

  @override
  String get errorParseEmpty =>
      'The scanned receipt does not contain any readable text.';

  @override
  String get errorTransactionNotFound => 'That transaction no longer exists.';

  @override
  String get errorCategoryNotFound => 'That category no longer exists.';

  @override
  String get errorNotFound => 'The requested item could not be found.';

  @override
  String get errorAmountNotPositive => 'Enter an amount greater than zero.';

  @override
  String get errorCategoryMissing => 'Choose a category for this transaction.';

  @override
  String get errorDescriptionTooLong => 'The description is too long.';

  @override
  String get errorDateOutOfRange => 'Pick a date within this century.';

  @override
  String get errorBudgetNotPositive =>
      'The monthly budget must be greater than zero.';

  @override
  String errorBudgetCurrency(String code) {
    return 'Budgets are tracked in $code.';
  }

  @override
  String get errorBudgetCategoryMustBeExpense =>
      'Choose an expense category for this budget.';

  @override
  String get errorCategoryNameEmpty => 'Give the category a name.';

  @override
  String get errorCategoryNameTooLong =>
      'The name can be at most 60 characters.';

  @override
  String get errorCategoryInUse =>
      'This category is used by transactions, so it cannot be deleted.';

  @override
  String get errorCategoryKindMismatch =>
      'Choose a category that matches the transaction type.';

  @override
  String get errorPersonEmpty => 'Enter a person\'s name.';

  @override
  String get errorDebtNotFound => 'That debt entry no longer exists.';

  @override
  String errorDebtCurrency(String code) {
    return 'Debts are tracked in $code.';
  }

  @override
  String errorTransactionCurrency(String code) {
    return 'Transactions are tracked in $code.';
  }

  @override
  String errorReceiptCurrency(String code, String reportingCode) {
    return 'Receipts in $code are not supported. Enter the amount in $reportingCode.';
  }

  @override
  String get debtsTitle => 'Debts & Claims';

  @override
  String get debtsTooltip => 'Debts & Claims';

  @override
  String get debtsAddTooltip => 'Add debt or claim';

  @override
  String get debtsEmpty => 'No debts or claims yet.';

  @override
  String get debtsAll => 'All';

  @override
  String get debtsClaims => 'Claims';

  @override
  String get debtsDebts => 'Debts';

  @override
  String get debtsTotalClaims => 'Total Claims';

  @override
  String get debtsTotalDebts => 'Total Debts';

  @override
  String get debtsNetBalance => 'Net Balance';

  @override
  String get debtsAddTitle => 'New Debt / Claim';

  @override
  String get debtsEditTitle => 'Edit Debt / Claim';

  @override
  String get fieldPerson => 'Person';

  @override
  String get debtTypeDebt => 'I owe (Debt)';

  @override
  String get debtTypeClaim => 'Owed to me (Claim)';

  @override
  String get debtSettled => 'Settled';

  @override
  String get debtPending => 'Pending';

  @override
  String get debtMarkSettled => 'Mark settled';

  @override
  String get debtMarkPending => 'Mark pending';

  @override
  String get validationEnterPerson => 'Enter a person\'s name';

  @override
  String get debtsDeleteTitle => 'Delete debt or claim?';

  @override
  String debtsDeleteConfirm(String person) {
    return 'Delete the record for $person? This cannot be undone.';
  }

  @override
  String get navSettings => 'Settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAccountSection => 'Google Account';

  @override
  String settingsAccountSignedIn(Object email) {
    return 'Signed in as $email';
  }

  @override
  String get settingsAccountNotSignedIn => 'Not signed in';

  @override
  String get settingsAccountSignIn => 'Sign in to Google';

  @override
  String get settingsAccountSignOut => 'Sign out';

  @override
  String get settingsAccountSignedInSuccess => 'Signed in successfully';

  @override
  String get settingsAccountSignInFailed => 'Sign in failed. Please try again.';

  @override
  String get settingsBackupSection => 'Backup to Google Drive';

  @override
  String get settingsBackupSignInRequired =>
      'Sign in to Google to enable backup & restore.';

  @override
  String get settingsBackupSignInToBackup => 'Sign in to enable backup';

  @override
  String get settingsBackupSignInFailed =>
      'Google sign-in failed. Check OAuth setup and try again.';

  @override
  String get settingsBackupCreate => 'Create backup now';

  @override
  String get settingsBackupCreating => 'Creating backup…';

  @override
  String settingsBackupCreated(Object fileName) {
    return 'Backup created: $fileName';
  }

  @override
  String get settingsBackupCreateFailed => 'Backup could not be created.';

  @override
  String get settingsBackupListFailed => 'Backups could not be loaded.';

  @override
  String get settingsBackupNoBackups =>
      'No backups yet. Create your first backup.';

  @override
  String get settingsBackupRestore => 'Restore';

  @override
  String get settingsBackupRestoreConfirmTitle => 'Restore backup?';

  @override
  String settingsBackupRestoreConfirmMessage(Object fileName) {
    return 'This will replace all your current data with the backup from $fileName. This cannot be undone.';
  }

  @override
  String get settingsBackupRestored =>
      'Backup restored successfully. Please restart the app.';

  @override
  String get settingsBackupRestoreFailed => 'Restore failed';

  @override
  String get settingsBackupRestoreFinalizeFailed =>
      'Backup restored, but finalizing failed. Please restart the app.';

  @override
  String get settingsBackupDeleteConfirmTitle => 'Delete backup?';

  @override
  String settingsBackupDeleteConfirmMessage(Object fileName) {
    return 'Delete $fileName? This cannot be undone.';
  }

  @override
  String get settingsBackupDeleted => 'Backup deleted.';

  @override
  String get settingsBackupDeleteFailed => 'Failed to delete backup.';

  @override
  String get settingsAboutSection => 'About';

  @override
  String get settingsAboutVersion => 'Version';

  @override
  String get settingsAboutPackageName => 'Package name';

  @override
  String get settingsAboutDescription =>
      'Ant Budget - AI powered expense tracking with on-device receipt OCR.';
}
