import 'package:material_ui/material_ui.dart';

import '../../../app/formatters.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/user_profile.dart';
import '../models/master_data.dart';
import '../widgets/account_form_sheet.dart';
import '../widgets/category_form_sheet.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.isBalanceVisible});

  final bool isBalanceVisible;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _connected = true;
  bool _syncing = false;
  DateTime _lastSync = DateTime.now().subtract(const Duration(minutes: 12));
  bool _biometricEnabled = false;

  final List<MasterAccount> _accounts = MasterMockData.initialAccounts();
  final List<MasterCategory> _categories = MasterMockData.initialCategories();

  // ── Helpers ──────────────────────────────────────────────────
  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
      );
  }

  String _lastSyncLabel() {
    final diff = DateTime.now().difference(_lastSync);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} h ago';
    return Dates.short(_lastSync);
  }

  // ── Connection ───────────────────────────────────────────────
  Future<void> _syncNow() async {
    if (_syncing || !_connected) return;
    setState(() => _syncing = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() {
      _syncing = false;
      _lastSync = DateTime.now();
    });
    _showMessage('Sync complete.');
  }

  void _reconnect() {
    setState(() {
      _connected = true;
      _lastSync = DateTime.now();
    });
    _showMessage('Connected to Google Sheets.');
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
          'This removes the saved Web App URL and wipes all local data on this '
          'device. Data in your Google Sheet is not deleted.',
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

    if (confirmed == true && mounted) {
      setState(() {
        _connected = false;
        _accounts.clear();
        _categories.clear();
      });
      _showMessage('Disconnected. Local cache wiped.');
    }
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
  Future<void> _openAccountForm({MasterAccount? existing}) async {
    final result = await showAccountFormSheet(context, existing: existing);
    if (!mounted || result == null) return;

    if (result.removeRequested) {
      setState(() => _accounts.removeWhere((a) => a.id == existing?.id));
      _showMessage('Account removed.');
      return;
    }

    final item = result.item;
    if (item == null) return;

    setState(() {
      final index = _accounts.indexWhere((a) => a.id == item.id);
      if (index >= 0) {
        _accounts[index] = item;
      } else {
        _accounts.insert(0, item);
      }
    });
    _showMessage(result.isNew ? 'Account added.' : 'Account updated.');
  }

  Future<void> _openCategoryForm({MasterCategory? existing}) async {
    final result = await showCategoryFormSheet(context, existing: existing);
    if (!mounted || result == null) return;

    if (result.removeRequested) {
      setState(() => _categories.removeWhere((c) => c.id == existing?.id));
      _showMessage('Category removed.');
      return;
    }

    final item = result.item;
    if (item == null) return;

    setState(() {
      final index = _categories.indexWhere((c) => c.id == item.id);
      if (index >= 0) {
        _categories[index] = item;
      } else {
        _categories.insert(0, item);
      }
    });
    _showMessage(result.isNew ? 'Category added.' : 'Category updated.');
  }

  void _seedPresets() {
    final existingNames = _categories.map((c) => c.name.toLowerCase()).toSet();
    final toAdd = MasterMockData.presets()
        .where((c) => !existingNames.contains(c.name.toLowerCase()))
        .toList();

    if (toAdd.isEmpty) {
      _showMessage('All preset categories are already added.');
      return;
    }

    setState(() => _categories.addAll(toAdd));
    _showMessage('${toAdd.length} preset categories added.');
  }

  // ── Build ────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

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
                      child: Center(
                        child: Text(
                          kMockUser.initials,
                          style: TextStyle(
                            color: palette.inkMuted,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            kMockUser.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.rowTitle.copyWith(
                              color: palette.ink,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            kMockUser.email,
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
            const _SectionLabel('Connection'),
            const SizedBox(height: 8),
            _buildConnectionCard(palette),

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
              child: _accounts.isEmpty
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
                        for (var i = 0; i < _accounts.length; i++) ...[
                          _AccountRow(
                            account: _accounts[i],
                            isBalanceVisible: widget.isBalanceVisible,
                            onTap: () =>
                                _openAccountForm(existing: _accounts[i]),
                          ),
                          if (i != _accounts.length - 1)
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
                  if (_categories.isEmpty)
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
                    for (var i = 0; i < _categories.length; i++) ...[
                      _CategoryRow(
                        category: _categories[i],
                        onTap: () =>
                            _openCategoryForm(existing: _categories[i]),
                      ),
                      if (i != _categories.length - 1)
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
              child: _connected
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
  Widget _buildConnectionCard(AppPalette palette) {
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
                    color: _connected ? palette.income : palette.expense,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  _connected ? 'Connected' : 'Not connected',
                  style: TextStyle(
                    color: _connected ? palette.income : palette.expense,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(height: 1, color: palette.hairline),
          _connectionRow(palette, 'Web App URL', 'Not yet'),
          if (_connected) ...[
            Container(height: 1, color: palette.hairline),
            _connectionRow(palette, 'Last synced', _lastSyncLabel()),
          ],
          Container(height: 1, color: palette.hairline),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: _connected
                ? Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 44,
                          child: FilledButton(
                            onPressed: _syncing ? null : _syncNow,
                            style: FilledButton.styleFrom(
                              backgroundColor: palette.ctaBackground,
                              foregroundColor: palette.ctaForeground,
                              disabledBackgroundColor: palette.ctaBackground
                                  .withValues(alpha: 0.5),
                              disabledForegroundColor: palette.ctaForeground,
                              elevation: 0,
                              shape: const StadiumBorder(),
                              textStyle: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            child: _syncing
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
                      const SizedBox(width: 8),
                      Expanded(
                        child: SizedBox(
                          height: 44,
                          child: OutlinedButton(
                            onPressed: () => _showMessage(
                              'URL editing is not available yet.',
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: palette.ink,
                              side: BorderSide(color: palette.border),
                              shape: const StadiumBorder(),
                              textStyle: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            child: const Text('Change URL'),
                          ),
                        ),
                      ),
                    ],
                  )
                : SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: FilledButton(
                      onPressed: _reconnect,
                      style: FilledButton.styleFrom(
                        backgroundColor: palette.ctaBackground,
                        foregroundColor: palette.ctaForeground,
                        elevation: 0,
                        shape: const StadiumBorder(),
                        textStyle: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      child: const Text('Connect Google Sheets'),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _connectionRow(AppPalette palette, String label, String value) {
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
                color: palette.ink,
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

  final MasterAccount account;
  final bool isBalanceVisible;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final balanceText = isBalanceVisible
        ? Money.formatWhole(account.openingBalance)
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
                      account.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.rowTitle.copyWith(
                        color: palette.ink,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${account.type.label} • Opening $balanceText',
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

  final MasterCategory category;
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
                      category.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.rowTitle.copyWith(
                        color: palette.ink,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      category.type.label,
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
