import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';

enum MasterAccountType { cash, bank, eWallet }

extension MasterAccountTypeX on MasterAccountType {
  String get label {
    switch (this) {
      case MasterAccountType.cash:
        return 'Cash';
      case MasterAccountType.bank:
        return 'Bank';
      case MasterAccountType.eWallet:
        return 'E-Wallet';
    }
  }
}

class MasterAccount {
  const MasterAccount({
    required this.id,
    required this.name,
    required this.type,
    required this.openingBalance,
    this.isActive = true,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final MasterAccountType type;
  final double openingBalance;
  final bool isActive;
  final DateTime updatedAt;

  MasterAccount copyWith({
    String? id,
    String? name,
    MasterAccountType? type,
    double? openingBalance,
    bool? isActive,
    DateTime? updatedAt,
  }) {
    return MasterAccount(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      openingBalance: openingBalance ?? this.openingBalance,
      isActive: isActive ?? this.isActive,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

enum MasterCategoryType { income, expense }

extension MasterCategoryTypeX on MasterCategoryType {
  String get label => this == MasterCategoryType.income ? 'Income' : 'Expense';
}

class MasterCategory {
  const MasterCategory({
    required this.id,
    required this.name,
    required this.type,
    required this.color,
    this.isActive = true,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final MasterCategoryType type;
  final Color color;
  final bool isActive;
  final DateTime updatedAt;

  MasterCategory copyWith({
    String? id,
    String? name,
    MasterCategoryType? type,
    Color? color,
    bool? isActive,
    DateTime? updatedAt,
  }) {
    return MasterCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      color: color ?? this.color,
      isActive: isActive ?? this.isActive,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class MasterMockData {
  MasterMockData._();

  static List<MasterAccount> initialAccounts() {
    final now = DateTime.now();
    return [
      MasterAccount(
        id: 'acc-1',
        name: 'BCA',
        type: MasterAccountType.bank,
        openingBalance: 12500000,
        updatedAt: now,
      ),
      MasterAccount(
        id: 'acc-2',
        name: 'Mandiri Tabungan',
        type: MasterAccountType.bank,
        openingBalance: 2400000,
        updatedAt: now,
      ),
      MasterAccount(
        id: 'acc-3',
        name: 'GoPay',
        type: MasterAccountType.eWallet,
        openingBalance: 850000,
        updatedAt: now,
      ),
      MasterAccount(
        id: 'acc-4',
        name: 'Dompet Tunai',
        type: MasterAccountType.cash,
        openingBalance: 700000,
        updatedAt: now,
      ),
    ];
  }

  static List<MasterCategory> initialCategories() {
    final now = DateTime.now();
    return [
      MasterCategory(
        id: 'cat-1',
        name: 'Gaji',
        type: MasterCategoryType.income,
        color: AppColors.catIndigo,
        updatedAt: now,
      ),
      MasterCategory(
        id: 'cat-2',
        name: 'Bonus',
        type: MasterCategoryType.income,
        color: AppColors.catPurple,
        updatedAt: now,
      ),
      MasterCategory(
        id: 'cat-3',
        name: 'Makan & Minum',
        type: MasterCategoryType.expense,
        color: AppColors.catAmber,
        updatedAt: now,
      ),
      MasterCategory(
        id: 'cat-4',
        name: 'Transportasi',
        type: MasterCategoryType.expense,
        color: AppColors.catTeal,
        updatedAt: now,
      ),
      MasterCategory(
        id: 'cat-5',
        name: 'Belanja',
        type: MasterCategoryType.expense,
        color: AppColors.catPink,
        updatedAt: now,
      ),
      MasterCategory(
        id: 'cat-6',
        name: 'Tagihan',
        type: MasterCategoryType.expense,
        color: AppColors.catPurple,
        updatedAt: now,
      ),
    ];
  }

  /// One-tap seed list — IDs are placeholders; real backend will mint UUIDs.
  static List<MasterCategory> presets() {
    final now = DateTime.now();
    return [
      MasterCategory(
        id: 'preset-1',
        name: 'Gaji',
        type: MasterCategoryType.income,
        color: AppColors.catIndigo,
        updatedAt: now,
      ),
      MasterCategory(
        id: 'preset-2',
        name: 'Bonus',
        type: MasterCategoryType.income,
        color: AppColors.catPurple,
        updatedAt: now,
      ),
      MasterCategory(
        id: 'preset-3',
        name: 'Investasi',
        type: MasterCategoryType.income,
        color: AppColors.catTeal,
        updatedAt: now,
      ),
      MasterCategory(
        id: 'preset-4',
        name: 'Makan & Minum',
        type: MasterCategoryType.expense,
        color: AppColors.catAmber,
        updatedAt: now,
      ),
      MasterCategory(
        id: 'preset-5',
        name: 'Transportasi',
        type: MasterCategoryType.expense,
        color: AppColors.catTeal,
        updatedAt: now,
      ),
      MasterCategory(
        id: 'preset-6',
        name: 'Belanja',
        type: MasterCategoryType.expense,
        color: AppColors.catPink,
        updatedAt: now,
      ),
      MasterCategory(
        id: 'preset-7',
        name: 'Tagihan',
        type: MasterCategoryType.expense,
        color: AppColors.catPurple,
        updatedAt: now,
      ),
      MasterCategory(
        id: 'preset-8',
        name: 'Hiburan',
        type: MasterCategoryType.expense,
        color: AppColors.catIndigo,
        updatedAt: now,
      ),
      MasterCategory(
        id: 'preset-9',
        name: 'Kesehatan',
        type: MasterCategoryType.expense,
        color: AppColors.catPink,
        updatedAt: now,
      ),
      MasterCategory(
        id: 'preset-10',
        name: 'Pendidikan',
        type: MasterCategoryType.expense,
        color: AppColors.catIndigo,
        updatedAt: now,
      ),
      MasterCategory(
        id: 'preset-11',
        name: 'Lainnya',
        type: MasterCategoryType.expense,
        color: AppColors.catGray,
        updatedAt: now,
      ),
    ];
  }
}
