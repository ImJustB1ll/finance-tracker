/// Hive CE box names. One box per sheet tab, lowercase snake_case.
///
/// These names appear in the app's documents directory as `<name>.hive`.
/// Do NOT rename without a migration (wiping local data is fine for a
/// fresh install, but existing users would lose cache).
class HiveBoxes {
  HiveBoxes._();

  static const String transactions = 'transactions';
  static const String accounts = 'accounts';
  static const String categories = 'categories';
  static const String debts = 'debts';
  static const String budgets = 'budgets';
  static const String savingsMeta = 'savings_meta';
  static const String syncQueue = 'sync_queue';

  static const List<String> all = [
    transactions,
    accounts,
    categories,
    debts,
    budgets,
    savingsMeta,
    syncQueue,
  ];
}
