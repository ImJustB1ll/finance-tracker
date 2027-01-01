import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../app/formatters.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/models/account_record.dart';
import '../../../core/models/category_record.dart';
import '../../../core/providers/finance_provider.dart';
import '../../../core/services/auth_service.dart';
import '../widgets/account_form_sheet.dart';
import '../widgets/category_form_sheet.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.isBalanceVisible});

  final bool isBalanceVisible;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _biometricEnabled = false;

  // ── Helpers ──────────────────────────────────────────────────

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
      );
  }

  String _lastSyncLabel(DateTime? last) {
    if (last == null) return 'Never';
    final diff = DateTime.now().difference(last);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} h ago';
    return Dates.short(last);
  }

  String _shortId(String? id) {
    if (id == null) return '—';
    if (id.length <= 14) return id;
    return '${id.substring(0, 10)}…${id.substring(id.length - 4)}';
  }

  // ── Connection ───────────────────────────────────────────────

  Future<void> _syncNow() async {
    final provider = context.read<FinanceProvider>();
    if (provider.isSyncing || !provider.isConnected) return;

    await provider.syncNow();
    if (!mounted) return;

    if (provider.lastError == null) {
      _showMessage('Sync complete.');
    } else {
      _showMessage('Sync failed: ${provider.lastError}');
    }
  }

  Future<void> _confirmDisconnect() async {
    final palette = context.palette;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: palette.sheetBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Disconnect & wipe?',
          style: TextStyle(
            color: palette.ink,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'This revokes the Google connection and wipes all local data on '
          'this device. Your spreadsheet in Google Drive is not deleted.',
          style: TextStyle(color: palette.inkMuted, fontSize: 14, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Cancel', style: TextStyle(color: palette.inkMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'Disconnect',
              style: TextStyle(
                color: palette.expense,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await AuthService.instance.disconnect();
    } catch (_) {
      // Best effort.
    }
    if (!mounted) return;

    try {
      await context.read<FinanceProvider>().disconnect();
    } catch (_) {
      // Best effort. StartupGate will still rebuild if provider notifies.
    }
    // StartupGate rebuilds automatically — this screen is disposed.
  }

  // ── Preferences ──────────────────────────────────────────────

  void _setCurrency(AppCurrency value) {
    if (appCurrency.value == value) return;
    appCurrency.value = value;
    _showMessage(
      'Currency set to ${value == AppCurrency.idr ? 'IDR' : 'USD'}.',
    );
  }

  // ── Master data ──────────────────────────────────────────────

  Future<void> _openAccountForm({AccountRecord? existing}) async {
    final result = await showAccountFormSheet(context, existing: existing);
    if (!mounted || result == null) return;

    final provider = context.read<FinanceProvider>();

    if (result.removeRequested) {
      final id = existing?.id;
      if (id != null) {
        await provider.deleteAccount(id);
        if (mounted) _showMessage('Account removed.');
      }
      return;
    }

    final item = result.item;
    if (item == null) return;

    await provider.saveAccount(item);
    if (mounted) {
      _showMessage(result.isNew ? 'Account added.' : 'Account updated.');
    }
  }

  Future<void> _openCategoryForm({CategoryRecord? existing}) async {
    final result = await showCategoryFormSheet(context, existing: existing);
    if (!mounted || result == null) return;

    final provider = context.read<FinanceProvider>();

    if (result.removeRequested) {
      final id = existing?.id;
      if (id != null) {
        await provider.deleteCategory(id);
        if (mounted) _showMessage('Category removed.');
      }
      return;
    }

    final item = result.item;
    if (item == null) return;

    await provider.saveCategory(item);
    if (mounted) {
      _showMessage(result.isNew ? 'Category added.' : 'Category updated.');
    }
  }

  void _seedPresets() {
    final provider = context.read<FinanceProvider>();
    final existing = provider.categories
        .map((c) => c.nama.toLowerCase())
        .toSet();
    final toAdd = _presetCategories()
        .where((c) => !existing.contains(c.nama.toLowerCase()))
        .toList();

    if (toAdd.isEmpty) {
      _showMessage('All preset categories are already added.');
      return;
    }

    for (final c in toAdd) {
      provider.saveCategory(c);
    }
    _showMessage('${toAdd.length} preset categories added.');
  }

  List<CategoryRecord> _presetCategories() {
    return [
      CategoryRecord(
        id: 'preset-gaji',
        nama: 'Gaji',
        tipe: CategoryType.pemasukan,
        warnaHex: '#5B6CFF',
      ),
      CategoryRecord(
        id: 'preset-bonus',
        nama: 'Bonus',
        tipe: CategoryType.pemasukan,
        warnaHex: '#9E77ED',
      ),
      CategoryRecord(
        id: 'preset-investasi',
        nama: 'Investasi',
        tipe: CategoryType.pemasukan,
        warnaHex: '#2ED3B7',
      ),
      CategoryRecord(
        id: 'preset-makan',
        nama: 'Makan & Minum',
        tipe: CategoryType.pengeluaran,
        warnaHex: '#FDB022',
      ),
      CategoryRecord(
        id: 'preset-transport',
        nama: 'Transportasi',
        tipe: CategoryType.pengeluaran,
        warnaHex: '#2ED3B7',
      ),
      CategoryRecord(
        id: 'preset-belanja',
        nama: 'Belanja',
        tipe: CategoryType.pengeluaran,
        warnaHex: '#F670C7',
      ),
      CategoryRecord(
        id: 'preset-tagihan',
        nama: 'Tagihan',
        tipe: CategoryType.pengeluaran,
        warnaHex: '#9E77ED',
      ),
      CategoryRecord(
        id: 'preset-hiburan',
        nama: 'Hiburan',
        tipe: CategoryType.pengeluaran,
        warnaHex: '#5B6CFF',
      ),
      CategoryRecord(
        id: 'preset-kesehatan',
        nama: 'Kesehatan',
        tipe: CategoryType.pengeluaran,
        warnaHex: '#F670C7',
      ),
      CategoryRecord(
        id: 'preset-pendidikan',
        nama: 'Pendidikan',
        tipe: CategoryType.pengeluaran,
        warnaHex: '#5B6CFF',
      ),
      CategoryRecord(
        id: 'preset-lain',
        nama: 'Lainnya',
        tipe: CategoryType.pengeluaran,
        warnaHex: '#98A2B3',
      ),
    ];
  }

  // ── Build ────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final provider = context.watch<FinanceProvider>();
    final user = AuthService.instance.currentUser;

    final accounts = provider.accounts;
    final categories = provider.categories;

    return ColoredBox(
      color: palette.canvas,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 132),
          children: [
            Text(
              'Settings',
              style: TextStyle(
                color: palette.ink,
                fontSize: 28,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 20),

            // ── Profile ──────────────────────────────────────
            const _SectionLabel('Profile'),
            const SizedBox(height: 8),
            _GroupedContainer(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: palette.border,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        user?.initials ?? '?',
                        style: TextStyle(
                          color: palette.inkMuted,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.displayName ?? 'Not signed in',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.rowTitle.copyWith(
                              color: palette.ink,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user?.email ?? '—',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.rowMeta.copyWith(
                              color: palette.inkMuted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ── Connection ───────────────────────────────────
            const _SectionLabel('Connection'),
            const SizedBox(height: 8),
            _buildConnectionCard(palette, provider),

            const SizedBox(height: 24),
            const _SectionLabel('Preferences'),
            const SizedBox(height: 8),
            _buildPreferencesCard(palette),

            const SizedBox(height: 24),
            _SectionHeader(
              label: 'Accounts',
              actionLabel: 'Add',
              onAction: () => _openAccountForm(),
            ),
            const SizedBox(height: 8),
            _GroupedContainer(
              child: accounts.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 22),
                      child: Center(
                        child: Text(
                          'No accounts yet',
                          style: TextStyle(
                            color: palette.inkMuted,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    )
                  : Column(
                      children: [
                        for (var i = 0; i < accounts.length; i++) ...[
                          _AccountRow(
                            account: accounts[i],
                            isBalanceVisible: widget.isBalanceVisible,
                            onTap: () =>
                                _openAccountForm(existing: accounts[i]),
                          ),
                          if (i != accounts.length - 1)
                            Container(height: 1, color: palette.hairline),
                        ],
                      ],
                    ),
            ),

            const SizedBox(height: 24),
            _SectionHeader(
              label: 'Categories',
              actionLabel: 'Add',
              onAction: () => _openCategoryForm(),
            ),
            const SizedBox(height: 8),
            _GroupedContainer(
              child: Column(
                children: [
                  if (categories.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 22),
                      child: Center(
                        child: Text(
                          'No categories yet',
                          style: TextStyle(
                            color: palette.inkMuted,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    )
                  else
                    for (var i = 0; i < categories.length; i++) ...[
                      _CategoryRow(
                        category: categories[i],
                        onTap: () => _openCategoryForm(existing: categories[i]),
                      ),
                      if (i != categories.length - 1)
                        Container(height: 1, color: palette.hairline),
                    ],
                  Container(height: 1, color: palette.hairline),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _seedPresets,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Add preset categories',
                                style: TextStyle(
                                  color: palette.ink,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: palette.inkMuted,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            const _SectionLabel('Data & Privacy'),
            const SizedBox(height: 8),
            _GroupedContainer(
              child: provider.isConnected
                  ? Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: _confirmDisconnect,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Disconnect & wipe local cache',
                                  style: TextStyle(
                                    color: palette.expense,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Text(
                        'Not connected — local cache is empty.',
                        style: TextStyle(color: palette.inkMuted, fontSize: 13),
                      ),
                    ),
            ),

            const SizedBox(height: 28),
            Center(
              child: Text(
                'Finance Tracker • 1.0.0+1',
                style: TextStyle(color: palette.inkMuted, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Connection card ──────────────────────────────────────────

  Widget _buildConnectionCard(AppPalette palette, FinanceProvider provider) {
    final isConnected = provider.isConnected;
    final isSyncing = provider.isSyncing;
    final pending = provider.pendingCount;
    final failed = provider.failedCount;

    return _GroupedContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Google Sheets',
                    style: AppTypography.rowTitle.copyWith(
                      color: palette.ink,
                      fontSize: 15,
                    ),
                  ),
                ),
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: isConnected ? palette.income : palette.expense,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  isConnected ? 'Connected' : 'Not connected',
                  style: TextStyle(
                    color: isConnected ? palette.income : palette.expense,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (isConnected) ...[
            Container(height: 1, color: palette.hairline),
            _connectionRow(
              palette,
              'Spreadsheet',
              _shortId(provider.spreadsheetId),
            ),
            Container(height: 1, color: palette.hairline),
            _connectionRow(
              palette,
              'Last synced',
              _lastSyncLabel(provider.lastSyncAt),
            ),
            if (pending > 0 || failed > 0) ...[
              Container(height: 1, color: palette.hairline),
              _connectionRow(
                palette,
                failed > 0 ? 'Failed syncs' : 'Pending syncs',
                failed > 0 ? '$failed (tap Sync Now to retry)' : '$pending',
                valueColor: failed > 0 ? palette.expense : palette.ink,
              ),
            ],
            Container(height: 1, color: palette.hairline),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: SizedBox(
                width: double.infinity,
                height: 44,
                child: FilledButton(
                  onPressed: isSyncing ? null : _syncNow,
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.ctaBackground,
                    foregroundColor: palette.ctaForeground,
                    disabledBackgroundColor: palette.ctaBackground.withValues(
                      alpha: 0.5,
                    ),
                    disabledForegroundColor: palette.ctaForeground,
                    elevation: 0,
                    shape: const StadiumBorder(),
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: isSyncing
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: palette.ctaForeground,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text('Syncing…'),
                          ],
                        )
                      : const Text('Sync Now'),
                ),
              ),
            ),
          ] else ...[
            Container(height: 1, color: palette.hairline),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Text(
                'Your sheet will be created on next sign-in.',
                style: TextStyle(color: palette.inkMuted, fontSize: 12),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _connectionRow(
    AppPalette palette,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: palette.inkMuted, fontSize: 13),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: valueColor ?? palette.ink,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Preferences card ─────────────────────────────────────────

  Widget _buildPreferencesCard(AppPalette palette) {
    return _GroupedContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Text(
              'Currency',
              style: AppTypography.rowTitle.copyWith(
                color: palette.ink,
                fontSize: 15,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Text(
              'Display currency across the app. Mock rate: 1 USD = '
              'Rp ${Money.idrPerUsd.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}.',
              style: TextStyle(color: palette.inkMuted, fontSize: 12),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
            child: ValueListenableBuilder<AppCurrency>(
              valueListenable: appCurrency,
              builder: (context, currency, _) => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _PillButton(
                    label: 'IDR',
                    selected: currency == AppCurrency.idr,
                    onTap: () => _setCurrency(AppCurrency.idr),
                  ),
                  _PillButton(
                    label: 'USD',
                    selected: currency == AppCurrency.usd,
                    onTap: () => _setCurrency(AppCurrency.usd),
                  ),
                ],
              ),
            ),
          ),
          Container(height: 1, color: palette.hairline),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Biometric lock',
                        style: AppTypography.rowTitle.copyWith(
                          color: palette.ink,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Placeholder until local_auth is added.',
                        style: TextStyle(color: palette.inkMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Switch.adaptive(
                  value: _biometricEnabled,
                  onChanged: (v) {
                    setState(() => _biometricEnabled = v);
                    _showMessage('Biometric lock is not wired yet.');
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Local layout helpers ───────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: AppTypography.microLabel.copyWith(color: context.palette.inkMuted),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label, this.actionLabel, this.onAction});

  final String label;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        Expanded(
          child: Text(
            label.toUpperCase(),
            style: AppTypography.microLabel.copyWith(color: palette.inkMuted),
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: palette.ink,
              padding: EdgeInsets.zero,
              minimumSize: const Size(44, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            child: Text(actionLabel!),
          ),
      ],
    );
  }
}

class _GroupedContainer extends StatelessWidget {
  const _GroupedContainer({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.hairline),
      ),
      child: ClipRRect(borderRadius: BorderRadius.circular(19), child: child),
    );
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({
    required this.account,
    required this.isBalanceVisible,
    required this.onTap,
  });

  final AccountRecord account;
  final bool isBalanceVisible;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final balanceText = isBalanceVisible
        ? Money.formatWhole(account.saldoAwal)
        : '••••••';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      account.nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.rowTitle.copyWith(
                        color: palette.ink,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      account.isActive
                          ? '${account.tipe.label} • Opening $balanceText'
                          : '${account.tipe.label} • Archived',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.rowMeta.copyWith(
                        color: palette.inkMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: palette.inkMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.category, required this.onTap});

  final CategoryRecord category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: category.color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.rowTitle.copyWith(
                        color: palette.ink,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      category.tipe.label,
                      style: AppTypography.rowMeta.copyWith(
                        color: palette.inkMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: palette.inkMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: selected ? palette.ctaBackground : Colors.transparent,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? palette.ctaBackground : palette.border,
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? palette.ctaForeground : palette.ink,
              fontSize: 13.5,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
