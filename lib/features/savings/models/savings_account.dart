import 'package:material_ui/material_ui.dart';

class SavingsActivity {
  const SavingsActivity({
    required this.id,
    required this.amount,
    required this.date,
    this.note = '',
  });

  final String id;
  final double amount;
  final DateTime date;
  final String note;
}

enum SavingsPlatformType { bank, eWallet, cash }

extension SavingsPlatformTypeX on SavingsPlatformType {
  String get label {
    switch (this) {
      case SavingsPlatformType.bank:
        return 'Bank';
      case SavingsPlatformType.eWallet:
        return 'E-Wallet';
      case SavingsPlatformType.cash:
        return 'Cash';
    }
  }
}

class SavingsAccount {
  const SavingsAccount({
    required this.id,
    required this.name,
    required this.platformType,
    required this.balance,
    this.targetAmount,
    required this.color,
    this.note = '',
    required this.updatedAt,
    this.activity = const [],
  });

  final String id;
  final String name;
  final SavingsPlatformType platformType;

  /// Mock balance. In Phase 1 this becomes derived from
  /// Master_Akun.saldo_awal + Transaksi.
  final double balance;

  /// Optional per-account target.
  final double? targetAmount;
  final Color color;
  final String note;
  final DateTime updatedAt;
  final List<SavingsActivity> activity;

  bool get hasTarget => targetAmount != null && targetAmount! > 0;

  bool get isTargetReached => hasTarget && balance >= targetAmount!;

  double get targetProgress {
    if (!hasTarget) return 0;
    return (balance / targetAmount!).clamp(0.0, 1.0);
  }

  double get targetRemaining {
    if (!hasTarget) return 0;
    return (targetAmount! - balance).clamp(0.0, targetAmount!);
  }

  String get typeLabel => platformType.label;

  SavingsAccount copyWith({
    String? id,
    String? name,
    SavingsPlatformType? platformType,
    double? balance,
    double? targetAmount,
    bool clearTarget = false,
    Color? color,
    String? note,
    DateTime? updatedAt,
    List<SavingsActivity>? activity,
  }) {
    return SavingsAccount(
      id: id ?? this.id,
      name: name ?? this.name,
      platformType: platformType ?? this.platformType,
      balance: balance ?? this.balance,
      targetAmount: clearTarget ? null : (targetAmount ?? this.targetAmount),
      color: color ?? this.color,
      note: note ?? this.note,
      updatedAt: updatedAt ?? this.updatedAt,
      activity: activity ?? this.activity,
    );
  }
}

class SavingsMockData {
  SavingsMockData._();

  /// Total: Rp 8.500.000 across 4 accounts.
  /// Targets: 3 set, 1 met (GoPay).
  static List<SavingsAccount> initial() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return [
      SavingsAccount(
        id: 'sa-1',
        name: 'BCA Tabungan',
        platformType: SavingsPlatformType.bank,
        balance: 4200000,
        targetAmount: 10000000,
        color: const Color(0xFF2F3E9E),
        note: 'Main savings',
        updatedAt: today.subtract(const Duration(days: 1)),
        activity: [
          SavingsActivity(
            id: 'act-1',
            amount: 500000,
            date: today.subtract(const Duration(days: 1)),
            note: 'Monthly transfer',
          ),
        ],
      ),
      SavingsAccount(
        id: 'sa-2',
        name: 'Mandiri Tabungan',
        platformType: SavingsPlatformType.bank,
        balance: 2400000,
        targetAmount: 5000000,
        color: const Color(0xFF0E7490),
        note: 'Emergency fund',
        updatedAt: today.subtract(const Duration(days: 3)),
        activity: [
          SavingsActivity(
            id: 'act-2',
            amount: 400000,
            date: today.subtract(const Duration(days: 3)),
            note: 'Auto debit',
          ),
        ],
      ),
      SavingsAccount(
        id: 'sa-3',
        name: 'GoPay',
        platformType: SavingsPlatformType.eWallet,
        balance: 1200000,
        targetAmount: 1000000,
        color: const Color(0xFF6D28D9),
        note: 'E-wallet savings',
        updatedAt: today.subtract(const Duration(days: 2)),
        activity: [
          SavingsActivity(
            id: 'act-3',
            amount: 300000,
            date: today.subtract(const Duration(days: 2)),
            note: 'Top up savings',
          ),
        ],
      ),
      SavingsAccount(
        id: 'sa-4',
        name: 'Cash',
        platformType: SavingsPlatformType.cash,
        balance: 700000,
        color: const Color(0xFF475569),
        note: 'Cash envelope',
        updatedAt: today.subtract(const Duration(days: 5)),
        activity: [],
      ),
    ];
  }
}
