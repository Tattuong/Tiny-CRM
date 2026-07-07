import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';

import '../core/constants/iap_constants.dart';
import '../core/services/storage_service.dart';
import '../models/customer.dart';
import 'shop_provider.dart';

class CustomersProvider extends ChangeNotifier {
  static const _customersKey = 'tcm_customers';
  static const _contactRewardsKey = 'tcm_contact_rewards_date';
  static const _contactRewardsCountKey = 'tcm_contact_rewards_count';

  final List<Customer> _customers = [];
  bool _loaded = false;
  String _searchQuery = '';
  String _filter = 'all';

  List<Customer> get customers => List.unmodifiable(_customers);
  bool get isLoaded => _loaded;
  String get searchQuery => _searchQuery;
  String get filter => _filter;

  int get totalCount => _customers.length;

  List<Customer> get filteredCustomers {
    var list = _customers.toList();
    final q = _searchQuery.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list.where((c) {
        return c.name.toLowerCase().contains(q) ||
            c.notes.toLowerCase().contains(q) ||
            c.tags.any((t) => t.toLowerCase().contains(q));
      }).toList();
    }
    list = switch (_filter) {
      'overdue' => list.where((c) => c.isOverdue).toList(),
      'today' => list.where((c) => c.isDueToday).toList(),
      'upcoming' => list.where((c) => c.isUpcoming).toList(),
      'no_schedule' => list.where((c) => c.nextCallAt == null).toList(),
      _ => list,
    };
    list.sort((a, b) {
      if (a.nextCallAt == null && b.nextCallAt == null) {
        return b.createdAt.compareTo(a.createdAt);
      }
      if (a.nextCallAt == null) return 1;
      if (b.nextCallAt == null) return -1;
      return a.nextCallAt!.compareTo(b.nextCallAt!);
    });
    return list;
  }

  List<Customer> get overdueCustomers =>
      _customers.where((c) => c.isOverdue).toList()
        ..sort((a, b) => a.nextCallAt!.compareTo(b.nextCallAt!));

  List<Customer> get todayCustomers =>
      _customers.where((c) => c.isDueToday).toList()
        ..sort((a, b) => a.name.compareTo(b.name));

  List<Customer> get upcomingCustomers =>
      _customers.where((c) => c.isUpcoming).toList()
        ..sort((a, b) => a.nextCallAt!.compareTo(b.nextCallAt!));

  Future<void> load() async {
    if (_loaded) return;
    final raw = await StorageService.instance.getString(_customersKey);
    if (raw != null && raw.isNotEmpty) {
      final list = StorageService.decodeList(raw);
      _customers
        ..clear()
        ..addAll(list.map(Customer.fromJson));
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final data = _customers.map((c) => c.toJson()).toList();
    await StorageService.instance.saveString(_customersKey, StorageService.encodeList(data));
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setFilter(String filter) {
    _filter = filter;
    notifyListeners();
  }

  bool canAddCustomer(ShopProvider shop) {
    if (shop.hasUnlimitedCustomers) return true;
    return _customers.length < IapConstants.freeCustomerLimit;
  }

  int customerLimit(ShopProvider shop) =>
      shop.hasUnlimitedCustomers ? -1 : IapConstants.freeCustomerLimit;

  Future<Customer?> addCustomer({
    required String name,
    String notes = '',
    DateTime? lastContactAt,
    DateTime? nextCallAt,
    List<String> tags = const [],
    ShopProvider? shop,
  }) async {
    if (name.trim().isEmpty) return null;
    if (shop != null && !canAddCustomer(shop)) return null;

    final customer = Customer.create(
      name: name,
      notes: notes,
      lastContactAt: lastContactAt,
      nextCallAt: nextCallAt,
      tags: tags,
    );
    _customers.insert(0, customer);
    await _save();
    notifyListeners();

    if (shop != null) {
      await shop.addCoins(IapConstants.addCustomerReward, 'customerAddedReward');
    }
    return customer;
  }

  Future<void> updateCustomer(Customer customer) async {
    final index = _customers.indexWhere((c) => c.id == customer.id);
    if (index < 0) return;
    _customers[index] = customer;
    await _save();
    notifyListeners();
  }

  Future<void> deleteCustomer(String id) async {
    _customers.removeWhere((c) => c.id == id);
    await _save();
    notifyListeners();
  }

  Customer? findById(String id) {
    try {
      return _customers.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> markContactDone(String id, {DateTime? nextCallAt, ShopProvider? shop}) async {
    final customer = findById(id);
    if (customer == null) return;

    final wasOverdue = customer.isOverdue;
    final updated = customer.copyWith(
      lastContactAt: DateTime.now(),
      nextCallAt: nextCallAt,
      clearNextCall: nextCallAt == null,
    );
    await updateCustomer(updated);

    if (shop != null) {
      final reward = await _awardContactReward(wasOverdue);
      if (reward > 0) {
        await shop.addCoins(reward, wasOverdue ? 'overdueClearedReward' : 'contactDoneReward');
      }
    }
  }

  Future<int> _awardContactReward(bool wasOverdue) async {
    final today = _dateKey(DateTime.now());
    final lastDate = await StorageService.instance.getString(_contactRewardsKey);
    var count = await StorageService.instance.getInt(_contactRewardsCountKey) ?? 0;
    if (lastDate != today) {
      count = 0;
      await StorageService.instance.saveString(_contactRewardsKey, today);
    }
    if (count >= IapConstants.maxContactRewardsPerDay) return 0;

    count++;
    await StorageService.instance.saveInt(_contactRewardsCountKey, count);
    return wasOverdue ? IapConstants.overdueClearedReward : IapConstants.contactDoneReward;
  }

  Future<String> exportCsv({bool premiumOnly = false, bool hasExport = false}) async {
    if (premiumOnly && !hasExport) {
      return '';
    }
    final buffer = StringBuffer('Name,Notes,Last Contact,Next Call,Tags,Created\n');
    for (final c in _customers) {
      buffer.writeln([
        _csvEscape(c.name),
        _csvEscape(c.notes),
        c.lastContactAt?.toIso8601String() ?? '',
        c.nextCallAt?.toIso8601String() ?? '',
        _csvEscape(c.tags.join('; ')),
        c.createdAt.toIso8601String(),
      ].join(','));
    }
    return buffer.toString();
  }

  Future<void> shareExport({required bool hasExport}) async {
    final csv = await exportCsv(hasExport: hasExport);
    if (csv.isEmpty) return;
    await Share.share(csv, subject: 'Tiny CRM Export');
  }

  String _csvEscape(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  String _dateKey(DateTime dt) => '${dt.year}-${dt.month}-${dt.day}';
}
