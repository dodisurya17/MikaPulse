import 'package:intl/intl.dart';

import 'app_locale_provider.dart';

/// Centralized EN / ID localization strings for Finance Pulse.
///
/// Category keys stored in SQLite remain canonical English identifiers so
/// switching languages or restoring backups never fragments historical data.
class AppStrings {
  const AppStrings(this.language);

  final AppLanguage language;

  bool get isId => language == AppLanguage.id;
  String get intlLocale => language.intlLocale;

  String _t(String en, String id) => isId ? id : en;

  // Brand & common
  String get appName => 'Finance Pulse';
  String get cancel => _t('Cancel', 'Batal');
  String get save => _t('Save', 'Simpan');
  String get delete => _t('Delete', 'Hapus');
  String get edit => _t('Edit', 'Ubah');
  String get close => _t('Close', 'Tutup');
  String get gotIt => _t('Got it', 'Mengerti');
  String get confirm => _t('Confirm', 'Konfirmasi');
  String get continueLabel => _t('Continue', 'Lanjutkan');
  String get clear => _t('Clear', 'Reset');
  String get all => _t('All', 'Semua');
  String get income => _t('Income', 'Pemasukan');
  String get expense => _t('Expense', 'Pengeluaran');
  String get expenses => _t('Expenses', 'Pengeluaran');
  String get unassigned => _t('Unassigned', 'Tanpa dompet');
  String get unknownWallet => _t('Unknown wallet', 'Dompet tidak dikenal');
  String get successTitle => _t('Success!', 'Berhasil!');
  String get actionFailedTitle => _t('Action failed', 'Aksi gagal');

  // Navigation
  String get navHome => _t('Home', 'Beranda');
  String get navActivity => _t('Activity', 'Aktivitas');
  String get navInsights => _t('Insights', 'Wawasan');
  String get navProfile => _t('Profile', 'Profil');
  String get addTransactionTooltip => _t('Add transaction', 'Tambah transaksi');

  // Date helpers
  String formatFullDate(DateTime date) =>
      DateFormat('EEEE, dd MMMM yyyy', intlLocale).format(date);
  String formatMonthYear(DateTime date) =>
      DateFormat('MMMM yyyy', intlLocale).format(date);
  String formatShortMonthYear(DateTime date) =>
      DateFormat('MMM yyyy', intlLocale).format(date);
  String formatShortDayMonth(DateTime date) =>
      DateFormat('d MMM', intlLocale).format(date);
  String formatShortDate(DateTime date) =>
      DateFormat('dd MMM yyyy', intlLocale).format(date);
  String formatDateTime(DateTime date) =>
      DateFormat('dd/MM/yyyy · HH:mm', intlLocale).format(date);
  String formatDateTimeFull(DateTime date) =>
      DateFormat('dd MMM yyyy · HH:mm', intlLocale).format(date);

  List<String> get shortWeekdayLetters => isId
      ? const ['S', 'S', 'R', 'K', 'J', 'S', 'M']
      : const ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  // Category display localization (DB keeps canonical English keys)
  String categoryLabel(String canonicalCategory) {
    if (!isId) return canonicalCategory;
    return switch (canonicalCategory.trim().toLowerCase()) {
      'food & drink' || 'food' => 'Makanan & Minuman',
      'transport' => 'Transportasi',
      'shopping' => 'Belanja',
      'bills' => 'Tagihan',
      'entertainment' => 'Hiburan',
      'health' => 'Kesehatan',
      'education' => 'Pendidikan',
      'salary' => 'Gaji',
      'freelance' => 'Freelance',
      'business' => 'Bisnis',
      'investment' => 'Investasi',
      'gift' => 'Hadiah',
      'other' => 'Lainnya',
      _ => canonicalCategory,
    };
  }

  String walletTypeLabel(String type) {
    return switch (type.trim().toLowerCase()) {
      'cash' => _t('Cash', 'Tunai'),
      'bank' => _t('Bank Account', 'Rekening Bank'),
      'ewallet' || 'e-wallet' => _t('E-Wallet', 'E-Wallet'),
      'savings' => _t('Savings', 'Tabungan'),
      'investment' => _t('Investment', 'Investasi'),
      _ => _t('Other', 'Lainnya'),
    };
  }

  // Dashboard
  String get dashboardTitle => _t('Your money', 'Keuangan Anda');
  String get unableToLoadFinancialData =>
      _t('Unable to load financial data.', 'Tidak dapat memuat data keuangan.');
  String get currentMonth => _t('Current month', 'Bulan ini');
  String get selectedPeriod => _t('Selected period', 'Periode terpilih');
  String get totalBalance => _t('Total balance', 'Total saldo');
  String get acrossWallets => _t('Across wallets', 'Di semua dompet');
  String get showBalance => _t('Show balance', 'Tampilkan saldo');
  String get hideBalance => _t('Hide balance', 'Sembunyikan saldo');
  String get spendingOverview =>
      _t('Spending Overview', 'Ringkasan Pengeluaran');
  String get spendingLast7Days => _t(
    'Your spending in the last 7 days',
    'Pengeluaran Anda 7 hari terakhir',
  );
  String get expenseByCategory =>
      _t('Expense by Category', 'Pengeluaran per Kategori');
  String get expenseByCategorySubtitle => _t(
    'Where your money went in the selected period.',
    'Ke mana uang Anda mengalir pada periode terpilih.',
  );
  String get noExpensesInPeriod => _t(
    'No expenses in this period.',
    'Belum ada pengeluaran di periode ini.',
  );
  String showingTopCategories(int visible, int total) => isId
      ? 'Menampilkan $visible kategori teratas dari $total kategori'
      : 'Showing top $visible of $total categories';
  String get monthlyBudget => _t('Monthly Budget', 'Anggaran Bulanan');
  String get manage => _t('Manage', 'Kelola');
  String get unableToLoadBudgets =>
      _t('Unable to load budgets.', 'Tidak dapat memuat anggaran.');
  String get noBudgetsYet => _t('No budgets yet', 'Belum ada anggaran');
  String get createFirstBudget => _t(
    'Create your first monthly budget.',
    'Buat anggaran bulanan pertama Anda.',
  );
  String get unableToCalculateBudget => _t(
    'Unable to calculate budget usage.',
    'Tidak dapat menghitung pemakaian anggaran.',
  );
  String get totalMonthlyBudget =>
      _t('Total Monthly Budget', 'Total Anggaran Bulanan');
  String spentAmount(String formatted) =>
      isId ? 'Terpakai $formatted' : 'Spent $formatted';
  String get budgetExceeded => _t('Budget exceeded', 'Anggaran terlampaui');
  String percentUsed(int percent) =>
      isId ? '$percent% terpakai' : '$percent% used';
  String get overBudget => _t('Over budget', 'Melebihi anggaran');
  String get remaining => _t('Remaining', 'Tersisa');
  String budgetCategoriesFootnote(int count) => isId
      ? '$count kategori anggaran · dihitung dari kategori yang dianggarkan'
      : '$count budget categories · expenses from budgeted categories';
  String get recentTransactions =>
      _t('Recent Transactions', 'Transaksi Terbaru');
  String get seeAll => _t('See all', 'Lihat semua');
  String get noTransactionsInPeriod => _t(
    'No transactions in this period.',
    'Belum ada transaksi di periode ini.',
  );
  String vsLastMonthChange(String value) =>
      isId ? '$value vs bulan lalu' : '$value vs last month';
  String get noChangeVsLastMonth => _t('0% vs last month', '0% vs bulan lalu');
  String get newThisPeriod => _t('New this period', 'Baru periode ini');

  // Activity & Transactions
  String get activityTitle => _t('Activity', 'Aktivitas');
  String activitySubtitle(int count) => isId
      ? '$count transaksi tercatat'
      : '$count recorded ${count == 1 ? 'transaction' : 'transactions'}';
  String get searchTransactionsHint => _t(
    'Search title, note, category, wallet...',
    'Cari judul, catatan, kategori, dompet...',
  );
  String get recent2Days => _t('Recent', 'Terbaru');
  String get allHistory => _t('All History', 'Semua Riwayat');
  String get pickDate => _t('Pick Date', 'Pilih Tanggal');
  String get filterByDate => _t('Filter by date', 'Filter berdasarkan tanggal');
  String get allCategories => _t('All categories', 'Semua kategori');
  String get allWallets => _t('All wallets', 'Semua dompet');
  String get clearFilters => _t('Clear filters', 'Reset filter');
  String filteredResults(int count) =>
      isId ? '$count hasil' : '$count ${count == 1 ? 'result' : 'results'}';
  String get unableToLoadTransactions =>
      _t('Unable to load transactions.', 'Tidak dapat memuat transaksi.');
  String get unableToLoadWallets =>
      _t('Unable to load wallets.', 'Tidak dapat memuat dompet.');
  String get noMatchingTransactions =>
      _t('No matching transactions', 'Tidak ada transaksi yang cocok');
  String get noRecentTransactionsHint => _t(
    'No transactions in the last 2 days. Switch to All History or add a new transaction.',
    'Belum ada transaksi dalam 2 hari terakhir. Beralih ke Semua Riwayat atau tambah transaksi baru.',
  );
  String get adjustFiltersHint => _t(
    'Try adjusting your search or active filters.',
    'Coba ubah pencarian atau filter yang aktif.',
  );
  String get transactionSavedTitle =>
      _t('Transaction saved', 'Transaksi tersimpan');
  String get transactionSavedMsg =>
      _t('Transaction saved successfully.', 'Transaksi berhasil disimpan.');
  String get transactionUpdatedTitle =>
      _t('Transaction updated', 'Transaksi diperbarui');
  String get transactionUpdatedMsg =>
      _t('Transaction updated successfully.', 'Transaksi berhasil diperbarui.');
  String get transactionDeletedTitle =>
      _t('Transaction deleted', 'Transaksi dihapus');
  String get transactionDeletedMsg =>
      _t('Transaction deleted successfully.', 'Transaksi berhasil dihapus.');
  String get transactionDeleteFailedTitle =>
      _t('Transaction could not be deleted', 'Transaksi gagal dihapus');
  String get transactionDeleteFailedMsg =>
      _t('Failed to delete transaction.', 'Gagal menghapus transaksi.');
  String get deleteTransactionQuestion =>
      _t('Delete Transaction?', 'Hapus Transaksi?');
  String get deleteTransactionConfirmBody => _t(
    'This transaction will be permanently deleted. This action cannot be undone.',
    'Transaksi ini akan dihapus permanen. Tindakan ini tidak dapat dibatalkan.',
  );
  String get transactionDetail => _t('Transaction Detail', 'Detail Transaksi');
  String get wallet => _t('Wallet', 'Dompet');
  String get category => _t('Category', 'Kategori');
  String get date => _t('Date', 'Tanggal');
  String get note => _t('Note', 'Catatan');
  String get noNote => _t('No note', 'Tidak ada catatan');
  String get addTransaction => _t('Add Transaction', 'Tambah Transaksi');
  String get editTransaction => _t('Edit Transaction', 'Ubah Transaksi');
  String get titleLabel => _t('Title', 'Judul');
  String get titleHint =>
      _t('e.g. Lunch, Monthly Salary', 'mis. Makan siang, Gaji bulanan');
  String get amountLabel => _t('Amount (Rp)', 'Nominal (Rp)');
  String get amountHint => _t('e.g. 50000', 'mis. 50000');
  String get noteOptionalLabel => _t('Note (optional)', 'Catatan (opsional)');
  String get noteHint => _t('Add additional details...', 'Tambahkan detail...');
  String get selectWallet => _t('Select wallet', 'Pilih dompet');
  String get titleRequiredError =>
      _t('Please enter a title.', 'Judul tidak boleh kosong.');
  String get amountRequiredError => _t(
    'Please enter a valid amount greater than 0.',
    'Masukkan nominal yang valid lebih dari 0.',
  );
  String get walletRequiredError =>
      _t('Please select a wallet.', 'Silakan pilih dompet.');
  String get saveTransaction => _t('Save Transaction', 'Simpan Transaksi');
  String get updateTransaction =>
      _t('Update Transaction', 'Perbarui Transaksi');
  String get transactionSaveFailedTitle =>
      _t('Could not save transaction', 'Transaksi gagal disimpan');

  // Budget page & form
  String get manageBudgetSubtitle => _t(
    'Manage your monthly spending limits.',
    'Kelola batas pengeluaran bulanan Anda.',
  );
  String get categoryBudgets => _t('Category Budgets', 'Anggaran Kategori');
  String categoriesCount(int count) => isId
      ? '$count kategori'
      : '$count ${count == 1 ? 'category' : 'categories'}';
  String get unableToCalculateExpenses => _t(
    'Unable to calculate expenses.',
    'Tidak dapat menghitung pengeluaran.',
  );
  String get deleteBudgetQuestion => _t('Delete Budget?', 'Hapus Anggaran?');
  String deleteBudgetConfirm(String category, String month) => isId
      ? 'Hapus anggaran $category untuk periode $month?'
      : 'Delete the $category budget for $month?';
  String get budgetCreatedTitle => _t('Budget created', 'Anggaran dibuat');
  String get budgetCreatedMsg =>
      _t('Budget created successfully.', 'Anggaran berhasil dibuat.');
  String get budgetUpdatedTitle => _t('Budget updated', 'Anggaran diperbarui');
  String get budgetUpdatedMsg =>
      _t('Budget updated successfully.', 'Anggaran berhasil diperbarui.');
  String get budgetDeletedTitle => _t('Budget deleted', 'Anggaran dihapus');
  String get budgetDeletedMsg =>
      _t('Budget deleted successfully.', 'Anggaran berhasil dihapus.');
  String get budgetDeleteFailedTitle =>
      _t('Budget could not be deleted', 'Anggaran gagal dihapus');
  String get budgetDeleteFailedMsg =>
      _t('Failed to delete budget.', 'Gagal menghapus anggaran.');
  String get createBudget => _t('Create Budget', 'Buat Anggaran');
  String get editBudget => _t('Edit Budget', 'Ubah Anggaran');
  String get budgetAmountLabel =>
      _t('Monthly Limit (Rp)', 'Batas Bulanan (Rp)');
  String get saveBudget => _t('Save Budget', 'Simpan Anggaran');
  String get updateBudget => _t('Update Budget', 'Perbarui Anggaran');
  String get budgetSaveFailedTitle =>
      _t('Could not save budget', 'Anggaran gagal disimpan');
  String get noBudgetsEmptySubtitle => _t(
    'Tap the + button to set spending limits for your categories.',
    'Ketuk tombol + untuk mengatur batas pengeluaran per kategori.',
  );

  // Wallets & Transfers
  String get myWallets => _t('My Wallets', 'Dompet Saya');
  String get myWalletsSubtitle => _t(
    'Manage your money across accounts.',
    'Kelola uang Anda di berbagai akun.',
  );
  String get manageWalletsMenuSubtitle => _t(
    'Manage cash, bank accounts, and e-wallets.',
    'Kelola tunai, rekening bank, dan e-wallet.',
  );
  String get activeWallets => _t('Active Wallets', 'Dompet Aktif');
  String get archivedWallets => _t('Archived Wallets', 'Dompet Arsip');
  String walletsCount(int count) =>
      isId ? '$count dompet' : '$count ${count == 1 ? 'wallet' : 'wallets'}';
  String get walletCreatedTitle => _t('Wallet created', 'Dompet dibuat');
  String get walletCreatedMsg =>
      _t('Wallet created successfully.', 'Dompet berhasil dibuat.');
  String get walletUpdatedTitle => _t('Wallet updated', 'Dompet diperbarui');
  String get walletUpdatedMsg =>
      _t('Wallet updated successfully.', 'Dompet berhasil diperbarui.');
  String get walletArchivedTitle => _t('Wallet archived', 'Dompet diarsipkan');
  String get walletArchivedMsg =>
      _t('Wallet archived successfully.', 'Dompet berhasil diarsipkan.');
  String get walletRestoredTitle => _t('Wallet restored', 'Dompet dipulihkan');
  String get walletRestoredMsg =>
      _t('Wallet restored successfully.', 'Dompet berhasil dipulihkan.');
  String get walletActionFailedTitle =>
      _t('Wallet action failed', 'Aksi dompet gagal');
  String get archiveWalletQuestion => _t('Archive Wallet?', 'Arsipkan Dompet?');
  String archiveWalletConfirm(String name) => isId
      ? 'Arsipkan "$name"? Transaksi dan saldonya tetap tercatat.'
      : 'Archive "$name"? Its transactions and balance will remain recorded.';
  String get archive => _t('Archive', 'Arsipkan');
  String get restore => _t('Restore', 'Pulihkan');
  String get addWallet => _t('Add Wallet', 'Tambah Dompet');
  String get editWallet => _t('Edit Wallet', 'Ubah Dompet');
  String get walletNameLabel => _t('Wallet Name', 'Nama Dompet');
  String get walletType => _t('Wallet Type', 'Jenis Dompet');
  String get initialBalance => _t('Initial Balance (Rp)', 'Saldo Awal (Rp)');
  String get currentBalance =>
      _t('Current Balance (Rp)', 'Saldo Saat Ini (Rp)');
  String get transfers => _t('Transfers', 'Transfer');
  String get transferMoney => _t('Transfer Money', 'Transfer Dana');
  String get sourceWallet => _t('From Wallet', 'Dari Dompet');
  String get destinationWallet => _t('To Wallet', 'Ke Dompet');
  String get transferSuccessTitle =>
      _t('Transfer recorded', 'Transfer tercatat');
  String get transferSuccessMsg =>
      _t('Transfer saved successfully.', 'Transfer berhasil disimpan.');
  String get transferDeletedTitle => _t('Transfer deleted', 'Transfer dihapus');
  String get transferDeletedMsg =>
      _t('Transfer deleted successfully.', 'Transfer berhasil dihapus.');

  // Insights
  String get insightsTitle => _t('Insights', 'Wawasan');
  String get insightsSubtitle => _t(
    'Track trends and financial health.',
    'Pantau tren dan kesehatan finansial Anda.',
  );
  String get monthlyCashFlow => _t('Monthly cash flow', 'Arus kas bulanan');
  String monthPeriodLabel(int months) =>
      isId ? '$months Bulan' : '$months ${months == 1 ? 'Month' : 'Months'}';
  String get failedToLoadInsights =>
      _t('Failed to load insights.', 'Gagal memuat wawasan.');
  String get unableToLoadHealth => _t(
    'Unable to load financial health data.',
    'Tidak dapat memuat data kesehatan finansial.',
  );
  String get yourFinancialOverview =>
      _t('Your Financial Overview', 'Ringkasan Finansial Anda');
  String get savingsRate => _t('Savings Rate', 'Rasio Tabungan');
  String get savingsRateDesc => _t(
    'Income remaining after expenses',
    'Sisa pemasukan setelah pengeluaran',
  );
  String get expenseRatio => _t('Expense Ratio', 'Rasio Pengeluaran');
  String get expenseRatioDesc =>
      _t('Share of income spent', 'Porsi pemasukan yang dibelanjakan');
  String get budgetUtilization =>
      _t('Budget Utilization', 'Pemakaian Anggaran');
  String budgetUtilizationOf(String spent, String total) =>
      isId ? '$spent dari $total' : '$spent of $total';
  String get noBudgetConfigured =>
      _t('No budget configured', 'Belum ada anggaran');
  String get netCashFlow => _t('Net cash flow', 'Arus kas bersih');
  String get netCashFlowDesc =>
      _t('Income minus total expenses', 'Pemasukan dikurangi pengeluaran');
  String get financialHealthFootnote => _t(
    'Metrics are calculated from this month’s recorded income, expenses, and budgets.',
    'Metrik dihitung dari pemasukan, pengeluaran, dan anggaran yang tercatat bulan ini.',
  );
  String get expenseComparison =>
      _t('Expense comparison', 'Perbandingan pengeluaran');
  String get noExpensesLastComparable => _t(
    'No expenses in the comparable period last month',
    'Belum ada pengeluaran di periode pembanding bulan lalu',
  );
  String get noExpensesBothPeriods => _t(
    'No expenses in either comparable period',
    'Belum ada pengeluaran di kedua periode pembanding',
  );
  String get spendingUnchanged => _t(
    'Spending unchanged vs the same period last month',
    'Pengeluaran sama seperti periode yang sama bulan lalu',
  );
  String spendingHigherBy(String pct) => isId
      ? 'Pengeluaran naik $pct% dibanding periode sama bulan lalu'
      : 'Spending is $pct% higher vs the same period last month';
  String spendingLowerBy(String pct) => isId
      ? 'Pengeluaran turun $pct% dibanding periode sama bulan lalu'
      : 'Spending is $pct% lower vs the same period last month';
  String get categoryBreakdown => _t('Category breakdown', 'Rincian kategori');
  String get walletDistribution =>
      _t('Wallet distribution', 'Distribusi dompet');
  String get thisMonth => _t('This month', 'Bulan ini');
  String get lastMonth => _t('Last month', 'Bulan lalu');
  String get noChartData => _t(
    'Not enough data to display yet.',
    'Belum ada data untuk ditampilkan.',
  );

  // Notifications (In-app + Scheduled Reminders)
  String get notificationsTitle => _t('Notifications', 'Notifikasi');
  String get markAllRead => _t('Mark all read', 'Tandai semua dibaca');
  String get unableToLoadNotifications =>
      _t('Unable to load notifications.', 'Tidak dapat memuat notifikasi.');
  String get deleteNotificationTooltip =>
      _t('Delete notification', 'Hapus notifikasi');
  String get noNotificationsYet =>
      _t('No notifications yet', 'Belum ada notifikasi');
  String get financialUpdatesAppearHere => _t(
    'Financial updates will appear here.',
    'Pembaruan keuangan akan muncul di sini.',
  );
  String get notifIncomeRecorded => _t('Income recorded', 'Pemasukan dicatat');
  String get notifExpenseRecorded =>
      _t('Expense recorded', 'Pengeluaran dicatat');
  String get notifBudgetExceededTitle =>
      _t('Category budget exceeded', 'Anggaran kategori terlampaui');
  String get notifBudgetWarningTitle =>
      _t('Category budget almost reached', 'Anggaran kategori hampir habis');
  String notifBudgetExceededBody(String category, String period) => isId
      ? 'Pengeluaran $category sudah mencapai atau melewati anggaran periode $period.'
      : '$category spending has reached or exceeded your budget for $period.';
  String notifBudgetWarningBody(String category, String period) => isId
      ? 'Pengeluaran $category sudah mencapai 80% dari anggaran periode $period.'
      : '$category spending has reached 80% of your budget for $period.';

  // Scheduled Daily Reminders (Finance Pulse)
  String get reminderChannelName =>
      _t('Finance Pulse reminders', 'Pengingat Finance Pulse');
  String get reminderChannelDescription => _t(
    'Daily reminders to record your income and expenses.',
    'Pengingat harian untuk mencatat pemasukan dan pengeluaran.',
  );
  String get reminderNotifTitle =>
      _t('Time to log your finances', 'Saatnya catat keuangan Anda');
  String get reminderNotifBody => _t(
    'Take a quick moment to record today’s income and expenses in Finance Pulse.',
    'Luangkan sejenak untuk mencatat pemasukan dan pengeluaran hari ini di Finance Pulse.',
  );
  String get financeReminders => _t('Finance reminders', 'Pengingat keuangan');
  String get dailyFinanceReminders =>
      _t('Daily finance reminders', 'Pengingat transaksi harian');
  String get reminderAndroidOnly => _t(
    'Finance reminders are available on Android devices.',
    'Pengingat keuangan hanya tersedia di perangkat Android.',
  );
  String get reminderServiceUnavailable => _t(
    'Notification service is unavailable. Restart Finance Pulse and try again.',
    'Layanan notifikasi tidak tersedia. Mulai ulang Finance Pulse lalu coba lagi.',
  );
  String get reminderBlockedByAndroid => _t(
    'Reminders are enabled, but Android is blocking notifications.',
    'Pengingat aktif, tetapi Android sedang memblokir notifikasi.',
  );
  String get reminderEnabledDesc => _t(
    'Finance Pulse will remind you daily to record your transactions.',
    'Finance Pulse akan mengingatkan Anda setiap hari untuk mencatat transaksi.',
  );
  String get reminderDisabledDesc => _t(
    'Turn this on to receive daily transaction reminders.',
    'Aktifkan untuk menerima pengingat pencatatan transaksi harian.',
  );
  String get reminderScheduleHint => _t(
    '07:00 | 15:00 | 23:00 | Local device time',
    '07:00 | 15:00 | 23:00 | Waktu lokal perangkat',
  );
  String get openNotificationSettings =>
      _t('Open notification settings', 'Buka pengaturan notifikasi');
  String get notifDisabledTitle =>
      _t('Notifications disabled', 'Notifikasi dinonaktifkan');
  String get notifPermissionNeededMsg => _t(
    'Allow notifications in Android settings to receive Finance Pulse reminders.',
    'Izinkan notifikasi di pengaturan Android untuk menerima pengingat Finance Pulse.',
  );
  String get reminderUpdateFailedTitle => _t(
    'Reminder setting could not be updated',
    'Pengaturan pengingat gagal diperbarui',
  );

  // Profile & Personalization & Language
  String get profileTitle => _t('Profile', 'Profil');
  String get profileSubtitle => _t(
    'Manage your profile and finance settings.',
    'Kelola profil dan pengaturan keuangan Anda.',
  );
  String get loadingProfile => _t('Loading profile...', 'Memuat profil...');
  String get profileUnavailable =>
      _t('Profile unavailable', 'Profil tidak tersedia');
  String get setDisplayName =>
      _t('Set your display name', 'Atur nama tampilan');
  String get personalFinance => _t('Personal Finance', 'Keuangan Pribadi');
  String get editProfile => _t('Edit profile', 'Ubah profil');
  String get changeProfilePhoto =>
      _t('Change profile photo', 'Ganti foto profil');
  String get chooseAndCropPhoto =>
      _t('Choose and crop a photo', 'Pilih dan potong foto');
  String get editDisplayName => _t('Edit display name', 'Ubah nama tampilan');
  String get editDisplayNameSubtitle => _t(
    'Change the name shown in Finance Pulse',
    'Ubah nama yang ditampilkan di Finance Pulse',
  );
  String get displayNameLabel => _t('Display name', 'Nama tampilan');
  String get displayNameHint => _t('Enter your name', 'Masukkan nama Anda');
  String get nameCannotBeEmpty =>
      _t('Name cannot be empty.', 'Nama tidak boleh kosong.');
  String get profileUpdatedTitle => _t('Profile updated', 'Profil diperbarui');
  String get displayNameUpdatedMsg => _t(
    'Your display name has been updated.',
    'Nama tampilan Anda berhasil diperbarui.',
  );
  String get profilePhotoUpdatedMsg => _t(
    'Your profile photo has been updated.',
    'Foto profil Anda berhasil diperbarui.',
  );
  String get profileUpdateFailedTitle =>
      _t('Profile could not be updated', 'Profil gagal diperbarui');
  String get profilePhotoFailedTitle =>
      _t('Profile photo could not be updated', 'Foto profil gagal diperbarui');
  String get cropProfilePhotoTitle =>
      _t('Crop profile photo', 'Potong foto profil');
  String get adjustBalanceBgTitle =>
      _t('Adjust Total Balance background', 'Sesuaikan latar Total Saldo');
  String get personalization => _t('Personalization', 'Personalisasi');
  String get totalBalanceBg =>
      _t('Total Balance background', 'Latar Total Saldo');
  String get totalBalanceBgSubtitle => _t(
    'Choose, crop, and position your photo.',
    'Pilih, potong, dan atur posisi foto Anda.',
  );
  String get chooseAndCropBtn =>
      _t('Choose & crop photo', 'Pilih & potong foto');
  String get useDefaultTheme => _t('Use default theme', 'Gunakan tema bawaan');
  String get appearanceUpdatedTitle =>
      _t('Appearance updated', 'Tampilan diperbarui');
  String get balanceBgUpdatedMsg => _t(
    'Total Balance background has been updated.',
    'Latar Total Saldo berhasil diperbarui.',
  );
  String get balanceBgFailedTitle =>
      _t('Background could not be updated', 'Latar gagal diperbarui');
  String get appearanceRestoredTitle =>
      _t('Appearance restored', 'Tampilan dipulihkan');
  String get defaultBgRestoredMsg => _t(
    'The default Finance Pulse card theme is active again.',
    'Tema kartu bawaan Finance Pulse aktif kembali.',
  );
  String get balanceBgRestoreFailedTitle =>
      _t('Background could not be restored', 'Latar gagal dipulihkan');
  String get totalBalanceLayout =>
      _t('Total Balance layout', 'Tata letak Total Saldo');
  String get totalBalanceLayoutSubtitle => _t(
    'Choose how the balance information is aligned.',
    'Pilih perataan informasi saldo pada kartu.',
  );
  String get alignLeft => _t('Left', 'Kiri');
  String get alignCenter => _t('Center', 'Tengah');
  String get alignRight => _t('Right', 'Kanan');
  String get layoutPrefFailedTitle => _t(
    'Layout preference could not be saved',
    'Preferensi tata letak gagal disimpan',
  );
  String get financialManagement =>
      _t('Financial management', 'Manajemen keuangan');
  String get dataAndBackup => _t('Data & backup', 'Data & cadangan');
  String get preferences => _t('Preferences', 'Preferensi');
  String get languageSectionTitle => _t('Language', 'Bahasa');
  String get languageSectionSubtitle => _t(
    'Switch app language between English and Indonesian.',
    'Ubah bahasa aplikasi antara Inggris dan Indonesia.',
  );
  String languageChangedMsg(String langName) => isId
      ? 'Bahasa aplikasi diubah ke $langName.'
      : 'App language switched to $langName.';
  String get currencyTitle => _t('Currency', 'Mata Uang');
  String get currencySubtitle =>
      _t('Indonesian Rupiah (IDR)', 'Rupiah Indonesia (IDR)');
  String get about => _t('About', 'Tentang');
  String get appearanceTitle => _t('Appearance', 'Tampilan');
  String get colorThemeSection => _t('Color Theme', 'Tema Warna');
  String get interfaceStyleSection => _t('Interface Style', 'Gaya Antarmuka');
  String get createBackupShort => _t('Create Backup', 'Buat Cadangan');
  String get restoreShort => _t('Restore', 'Pulihkan');
  String get dailyBackupShort => _t('Daily backup', 'Cadangan harian');
  String get openSettingsShort => _t('Open settings', 'Buka pengaturan');
  String get permissionOffShort => _t('Blocked by Android', 'Diblokir Android');
  String get reminderTimeCompact => '07:00 · 15:00 · 23:00';
  String get createdByWatermark => 'Created by Odi Surya';
  String get aboutSubtitle => _t(
    'Offline personal finance workspace · Version 1.0.0',
    'Pengelola keuangan pribadi offline · Versi 1.0.0',
  );

  // Local Encrypted Backup & Restore
  String get localBackupTitle =>
      _t('Local Encrypted Backup', 'Cadangan Lokal Terenkripsi');
  String get localBackupSubtitle => _t(
    'AES-256-GCM encrypted · Internal device storage',
    'Terenkripsi AES-256-GCM · Penyimpanan internal HP',
  );
  String get backupSecurityTitle =>
      _t('Backup encryption & storage', 'Enkripsi & penyimpanan cadangan');
  String backupSecurityBody(String folderPath) => isId
      ? 'Cadangan Finance Pulse dienkripsi menggunakan AES-256-GCM dengan derivasi kunci PBKDF2-HMAC-SHA256 dari kata sandi (passphrase) Anda, lalu disimpan secara lokal di:\n\n$folderPath\n\nTidak ada data yang dikirim ke internet atau cloud. Simpan kata sandi Anda dengan aman karena file cadangan tidak dapat dipulihkan tanpa kata sandi tersebut.'
      : 'Finance Pulse backups are encrypted locally with AES-256-GCM using a key derived via PBKDF2-HMAC-SHA256 from your passphrase, then stored on internal device storage at:\n\n$folderPath\n\nNo data is sent to any cloud or server. Keep your passphrase safe—encrypted backups cannot be recovered without it.';
  String get noLocalBackupYet => _t(
    'No encrypted backup has been created on this device yet.',
    'Belum ada cadangan terenkripsi di perangkat ini.',
  );
  String lastBackupLabel(String formatted) =>
      isId ? 'Cadangan terakhir: $formatted' : 'Last backup: $formatted';
  String storedBackupsCount(int count) => isId
      ? '$count file cadangan tersimpan di perangkat'
      : '$count backup ${count == 1 ? 'file' : 'files'} stored on device';
  String get backUpNow => _t('Back Up Now', 'Cadangkan Sekarang');
  String get creatingBackup =>
      _t('Encrypting backup...', 'Mengenkripsi cadangan...');
  String get restoreBackup => _t('Restore Backup', 'Pulihkan Cadangan');
  String get restoringBackup =>
      _t('Restoring backup...', 'Memulihkan cadangan...');
  String get backupPassphraseTitle => _t('Encrypt Backup', 'Enkripsi Cadangan');
  String get setupAutoBackupPassphraseTitle =>
      _t('Set Backup Passphrase', 'Atur Kata Sandi Cadangan');
  String get backupPassphraseDesc => _t(
    'Enter a passphrase (min. 6 characters) to encrypt your backup file with AES-256-GCM.',
    'Masukkan kata sandi (min. 6 karakter) untuk mengenkripsi file cadangan dengan AES-256-GCM.',
  );
  String get passphraseLabel => _t('Passphrase', 'Kata sandi cadangan');
  String get confirmPassphraseLabel =>
      _t('Confirm passphrase', 'Konfirmasi kata sandi');
  String get passphraseTooShort => _t(
    'Passphrase must be at least 6 characters.',
    'Kata sandi minimal 6 karakter.',
  );
  String get passphraseMismatch =>
      _t('Passphrases do not match.', 'Konfirmasi kata sandi tidak cocok.');
  String get backupCompleteTitle =>
      _t('Encrypted backup complete', 'Cadangan terenkripsi selesai');
  String backupCompleteMsg(String fileName, int recordCount) => isId
      ? '$fileName berhasil disimpan di penyimpanan internal ($recordCount data).'
      : '$fileName saved to internal storage ($recordCount records).';
  String get backupFailedTitle => _t('Backup failed', 'Cadangan gagal');
  String get selectBackupToRestore =>
      _t('Select a local backup', 'Pilih file cadangan lokal');
  String get noBackupFilesFound => _t(
    'No local backup files found in storage yet.',
    'Belum ada file cadangan lokal di penyimpanan.',
  );
  String get enterRestorePassphraseTitle =>
      _t('Decrypt & Restore', 'Dekripsi & Pulihkan');
  String enterRestorePassphraseDesc(String fileName) => isId
      ? 'Masukkan kata sandi untuk mendekripsi "$fileName". Seluruh data keuangan saat ini di perangkat akan diganti dengan isi cadangan.'
      : 'Enter the passphrase to decrypt "$fileName". All current financial data on this device will be replaced with the backup contents.';
  String get restoreCompleteTitle =>
      _t('Backup restored', 'Cadangan dipulihkan');
  String restoreCompleteMsg(int recordCount) => isId
      ? 'Berhasil memulihkan $recordCount data keuangan dari cadangan terenkripsi.'
      : 'Successfully restored $recordCount financial records from encrypted backup.';
  String get restoreFailedTitle => _t('Restore failed', 'Pemulihan gagal');
  String get invalidPassphraseMsg => _t(
    'Incorrect passphrase or tampered backup file.',
    'Kata sandi salah atau file cadangan rusak.',
  );
  String get corruptedBackupMsg => _t(
    'Backup file format is invalid or corrupted.',
    'Format file cadangan tidak valid atau rusak.',
  );
  String get deleteBackupQuestion =>
      _t('Delete backup file?', 'Hapus file cadangan?');
  String deleteBackupConfirm(String fileName) => isId
      ? 'Hapus file cadangan "$fileName" dari penyimpanan internal?'
      : 'Delete backup file "$fileName" from internal storage?';
  String get backupDeletedMsg =>
      _t('Backup file deleted.', 'File cadangan dihapus.');
  String get autoBackupTitle =>
      _t('Automatic daily backup', 'Cadangan harian otomatis');
  String get autoBackupAndroidOnly => _t(
    'Automatic scheduling is available on Android only.',
    'Penjadwalan otomatis hanya tersedia di Android.',
  );
  String get autoBackupNeedPassphrase => _t(
    'Set an encryption passphrase to enable automatic local backups.',
    'Atur kata sandi enkripsi untuk mengaktifkan cadangan lokal otomatis.',
  );
  String autoBackupRunsDailyAt(String time) => isId
      ? 'Berjalan otomatis setiap hari sekitar pukul $time.'
      : 'Runs automatically every day around $time.';
  String get autoBackupOffSubtitle => _t(
    'Automatically create an encrypted local backup once a day.',
    'Buat cadangan lokal terenkripsi otomatis sekali sehari.',
  );
  String dailyBackupTimeLabel(String time) =>
      isId ? 'Waktu cadangan harian · $time' : 'Daily backup time · $time';
  String get chooseDailyBackupTime =>
      _t('Choose daily backup time', 'Pilih waktu cadangan harian');
  String get changePassphrase => _t('Change passphrase', 'Ubah kata sandi');
  String get passphraseUpdatedTitle =>
      _t('Passphrase updated', 'Kata sandi diperbarui');
  String get passphraseUpdatedMsg => _t(
    'Future automatic backups will use your new encryption passphrase.',
    'Cadangan otomatis berikutnya akan menggunakan kata sandi enkripsi baru.',
  );
  String get backupScheduleUpdatedTitle =>
      _t('Backup schedule updated', 'Jadwal cadangan diperbarui');
  String autoBackupEnabledMsg(String time) => isId
      ? 'Cadangan lokal otomatis dijadwalkan setiap hari pukul $time.'
      : 'Automatic local backup is scheduled daily at $time.';
  String get autoBackupDisabledMsg => _t(
    'Automatic local backup has been turned off.',
    'Cadangan lokal otomatis telah dimatikan.',
  );
  String get backupTimeUpdatedTitle =>
      _t('Backup time updated', 'Waktu cadangan diperbarui');
  String backupTimeUpdatedMsg(String time) => isId
      ? 'Waktu cadangan harian diatur ke $time.'
      : 'Daily backup time set to $time.';
  String get scheduleUpdateFailedTitle =>
      _t('Schedule update failed', 'Jadwal gagal diperbarui');
  String lastAutoBackupIssue(String error) => isId
      ? 'Kendala cadangan otomatis terakhir: $error'
      : 'Last automatic backup issue: $error';
}
