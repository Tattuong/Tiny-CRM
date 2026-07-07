import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/customer.dart';
import '../../providers/customers_provider.dart';
import '../../providers/shop_provider.dart';
import '../main_shell.dart';
import '../shop/shop_screen.dart';

class CustomerFormSheet {
  static Future<void> show(BuildContext context, {Customer? customer}) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => _CustomerFormSheet(customer: customer),
    );
  }
}

class _CustomerFormSheet extends StatefulWidget {
  final Customer? customer;

  const _CustomerFormSheet({this.customer});

  @override
  State<_CustomerFormSheet> createState() => _CustomerFormSheetState();
}

class _CustomerFormSheetState extends State<_CustomerFormSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _notesCtrl;
  late final TextEditingController _tagCtrl;
  DateTime? _lastContact;
  DateTime? _nextCall;
  List<String> _tags = [];
  bool _saving = false;

  bool get isEditing => widget.customer != null;

  @override
  void initState() {
    super.initState();
    final c = widget.customer;
    _nameCtrl = TextEditingController(text: c?.name ?? '');
    _notesCtrl = TextEditingController(text: c?.notes ?? '');
    _tagCtrl = TextEditingController();
    _lastContact = c?.lastContactAt;
    _nextCall = c?.nextCallAt;
    _tags = List.from(c?.tags ?? []);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _notesCtrl.dispose();
    _tagCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final dateFmt = DateFormat.yMMMd();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    AppStrings.t(context, isEditing ? 'editCustomer' : 'addCustomer'),
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                ),
                IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: AppStrings.t(context, 'customerName'),
                prefixIcon: const Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: AppStrings.t(context, 'customerNotes'),
                prefixIcon: const Icon(Icons.notes_outlined),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 16),
            _DateRow(
              label: AppStrings.t(context, 'lastContact'),
              value: _lastContact != null ? dateFmt.format(_lastContact!) : AppStrings.t(context, 'noLastContact'),
              onPick: () => _pickDate(isNextCall: false),
              onClear: _lastContact != null ? () => setState(() => _lastContact = null) : null,
            ),
            const SizedBox(height: 10),
            _DateRow(
              label: AppStrings.t(context, 'nextCall'),
              value: _nextCall != null ? dateFmt.format(_nextCall!) : AppStrings.t(context, 'noNextCall'),
              onPick: () => _pickDate(isNextCall: true),
              onClear: _nextCall != null ? () => setState(() => _nextCall = null) : null,
            ),
            if (shop.hasCustomTags) ...[
              const SizedBox(height: 16),
              Text(AppStrings.t(context, 'tags'), style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ..._tags.asMap().entries.map((e) {
                    final color = AppColors.tagPalette[e.key % AppColors.tagPalette.length];
                    return Chip(
                      label: Text(e.value),
                      backgroundColor: color.withValues(alpha: 0.15),
                      deleteIcon: const Icon(Icons.close, size: 16),
                      onDeleted: () => setState(() => _tags.removeAt(e.key)),
                    );
                  }),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _tagCtrl,
                      decoration: InputDecoration(
                        hintText: AppStrings.t(context, 'addTag'),
                        isDense: true,
                      ),
                      onSubmitted: _addTag,
                    ),
                  ),
                  IconButton(onPressed: () => _addTag(_tagCtrl.text), icon: const Icon(Icons.add)),
                ],
              ),
            ],
            const SizedBox(height: 20),
            if (isEditing) ...[
              OutlinedButton.icon(
                onPressed: _saving ? null : _markContacted,
                icon: const Icon(Icons.phone_callback_rounded),
                label: Text(AppStrings.t(context, 'markContacted')),
              ),
              const SizedBox(height: 10),
            ],
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(AppStrings.t(context, 'save')),
            ),
            if (isEditing) ...[
              const SizedBox(height: 10),
              TextButton(
                onPressed: _saving ? null : _confirmDelete,
                style: TextButton.styleFrom(foregroundColor: AppColors.error),
                child: Text(AppStrings.t(context, 'deleteCustomer')),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _addTag(String value) {
    final tag = value.trim();
    if (tag.isEmpty || _tags.contains(tag)) return;
    setState(() {
      _tags.add(tag);
      _tagCtrl.clear();
    });
  }

  Future<void> _pickDate({required bool isNextCall}) async {
    final initial = (isNextCall ? _nextCall : _lastContact) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null) return;
    setState(() {
      if (isNextCall) {
        _nextCall = picked;
      } else {
        _lastContact = picked;
      }
    });
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.t(context, 'nameRequired'))),
      );
      return;
    }

    setState(() => _saving = true);
    final customers = context.read<CustomersProvider>();
    final shop = context.read<ShopProvider>();

    if (isEditing) {
      final updated = widget.customer!.copyWith(
        name: name,
        notes: _notesCtrl.text,
        lastContactAt: _lastContact,
        nextCallAt: _nextCall,
        clearLastContact: _lastContact == null,
        clearNextCall: _nextCall == null,
        tags: _tags,
      );
      await customers.updateCustomer(updated);
    } else {
      if (!customers.canAddCustomer(shop)) {
        if (mounted) {
          Navigator.pop(context);
          MainShell.of(context)?.openShop(tab: ShopRewardsTab.features);
        }
        return;
      }
      await customers.addCustomer(
        name: name,
        notes: _notesCtrl.text,
        lastContactAt: _lastContact,
        nextCallAt: _nextCall,
        tags: _tags,
        shop: shop,
      );
    }

    if (mounted) Navigator.pop(context);
  }

  Future<void> _markContacted() async {
    setState(() => _saving = true);
    final customers = context.read<CustomersProvider>();
    final shop = context.read<ShopProvider>();

    final next = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2035),
      helpText: AppStrings.t(context, 'setNextCall'),
    );

    await customers.markContactDone(
      widget.customer!.id,
      nextCallAt: next,
      shop: shop,
    );

    if (mounted) Navigator.pop(context);
  }

  Future<void> _confirmDelete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.t(context, 'deleteCustomer')),
        content: Text(AppStrings.t(context, 'deleteCustomerConfirm')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(AppStrings.t(context, 'cancel'))),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: Text(AppStrings.t(context, 'delete')),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    await context.read<CustomersProvider>().deleteCustomer(widget.customer!.id);
    if (mounted) Navigator.pop(context);
  }
}

class _DateRow extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onPick;
  final VoidCallback? onClear;

  const _DateRow({
    required this.label,
    required this.value,
    required this.onPick,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).brightness == Brightness.dark ? AppColors.darkSurface : AppColors.surfaceVariant,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onPick,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: const TextStyle(fontSize: 11, color: AppColors.onSurfaceVariant)),
                    const SizedBox(height: 2),
                    Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              if (onClear != null)
                IconButton(
                  onPressed: onClear,
                  icon: const Icon(Icons.clear, size: 18),
                  tooltip: AppStrings.t(context, 'clearDate'),
                ),
              const Icon(Icons.calendar_today_rounded, size: 18, color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }
}
