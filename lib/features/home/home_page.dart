import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../app/app_routes.dart';
import '../../app/locale_controller.dart';
import '../../app/theme_controller.dart';
import '../auth/auth_controller.dart';
import '../transactions/pick_date_range.dart';
import '../transactions/add_transaction_sheet.dart';
import '../../models/transaction_model.dart';
import 'tx_controller.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});

  final tx = Get.find<TxController>();
  final themeC = Get.find<ThemeController>();
  final localeC = Get.find<LocaleController>();
  final auth = Get.find<AuthController>();

  final _query = ''.obs;

  @override
  Widget build(BuildContext context) {
    final nf = NumberFormat('#,##0.00');

    return Scaffold(
      appBar: AppBar(
        title: Text('app_title'.tr),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'range') await pickDateRange(context, tx);
              if (v == 'asc') tx.setSort(SortOrder.asc);
              if (v == 'desc') tx.setSort(SortOrder.desc);
              if (v == 'lang') localeC.toggle();
              if (v == 'theme') themeC.toggle();
              if (v == 'export') Get.toNamed(AppRoutes.export);
              if (v == 'clear') tx.clearFilters();
              if (v == 'reports') Get.toNamed(AppRoutes.reports);
              if (v == 'about') {
                Get.dialog(AlertDialog(
                  title: Text('about'.tr),
                  content: const Text('Cash Book'),
                  actions: [TextButton(onPressed: Get.back, child: const Text('OK'))],
                ));
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'range', child: Text('select_date_range'.tr)),
              PopupMenuItem(value: 'asc', child: Text('sort_asc'.tr)),
              PopupMenuItem(value: 'desc', child: Text('sort_desc'.tr)),
              PopupMenuItem(value: 'reports', child: const Text('Reports')),
              PopupMenuItem(value: 'export', child: Text('export'.tr)),
              PopupMenuItem(value: 'lang', child: Text('language'.tr)),
              PopupMenuItem(value: 'theme', child: Text('theme'.tr)),
              PopupMenuItem(value: 'clear', child: Text('clear_filters'.tr)),
              PopupMenuItem(value: 'about', child: Text('about'.tr)),
            ],
          ),
        ],
      ),
      drawer: _drawer(),
      body: Obx(() {
        // تحميل القائمة + تطبيق البحث على قائمة الفلترة
        final base = tx.filtered;
        final q = _query.value.trim().toLowerCase();
        final list = q.isEmpty
            ? base
            : base.where((t) => t.description.toLowerCase().contains(q)).toList();

        return RefreshIndicator(
          onRefresh: tx.load,
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              _topSummary(context, nf),
              const SizedBox(height: 12),
              _searchBar(),
              const SizedBox(height: 10),
              _typeFilters(context),
              const SizedBox(height: 12),

              if (list.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 32),
                  child: Center(child: Text('no_transactions'.tr)),
                )
              else
                ...list.map((t) => _txTile(context, t, nf)),

              const SizedBox(height: 90),
            ],
          ),
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddSheet(context),
        icon: const Icon(Icons.add),
        label: Text('add_transaction'.tr),
      ),
    );
  }

  // ======= UI Parts =======

  Widget _topSummary(BuildContext context, NumberFormat nf) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: cs.surface,
        border: Border.all(color: Theme.of(context).dividerColor.withOpacity(.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('balance'.tr, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          Obx(() => Text(
                nf.format(tx.balance),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              )),
          const SizedBox(height: 12),
          Obx(() => Row(
                children: [
                  Expanded(
                    child: _miniStat(
                      context,
                      'total_received'.tr,
                      nf.format(tx.totalReceived),
                      Colors.green,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _miniStat(
                      context,
                      'total_paid'.tr,
                      nf.format(tx.totalPaid),
                      Colors.red,
                    ),
                  ),
                ],
              )),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _openAddSheet(context, type: TxType.received),
                  icon: const Icon(Icons.arrow_downward),
                  label: Text('received'.tr),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () => _openAddSheet(context, type: TxType.paid),
                  icon: const Icon(Icons.arrow_upward),
                  label: Text('paid'.tr),
                ),
              ),
              const SizedBox(width: 10),
              IconButton.filledTonal(
                onPressed: () => Get.toNamed(AppRoutes.export),
                icon: const Icon(Icons.ios_share),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniStat(BuildContext context, String title, String value, Color color) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withOpacity(.55),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(fontWeight: FontWeight.w900, color: color),
          ),
        ],
      ),
    );
  }

  Widget _searchBar() {
    return TextField(
      decoration: InputDecoration(
        hintText: 'Search...',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: Obx(() => _query.value.isEmpty
            ? const SizedBox.shrink()
            : IconButton(
                onPressed: () => _query.value = '',
                icon: const Icon(Icons.close),
              )),
      ),
      onChanged: (v) => _query.value = v,
    );
  }

  Widget _typeFilters(BuildContext context) {
    Widget chip(String label, bool sel, VoidCallback onTap) => Padding(
          padding: const EdgeInsetsDirectional.only(end: 8),
          child: ChoiceChip(
            label: Text(label),
            selected: sel,
            onSelected: (_) => onTap(),
          ),
        );

    return Obx(() {
      final s = tx.typeFilter.value;
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            chip('all'.tr, s == TypeFilter.all, () => tx.setType(TypeFilter.all)),
            chip('date'.tr, s == TypeFilter.date, () => pickDateRange(context, tx)),
            chip('received'.tr, s == TypeFilter.received, () => tx.setType(TypeFilter.received)),
            chip('paid'.tr, s == TypeFilter.paid, () => tx.setType(TypeFilter.paid)),
          ],
        ),
      );
    });
  }

  Widget _txTile(BuildContext context, TransactionModel t, NumberFormat nf) {
    final isRec = t.type == TxType.received;
    final color = isRec ? Colors.green : Colors.red;
    final dateStr = DateFormat('yyyy-MM-dd').format(t.date);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Slidable(
        endActionPane: ActionPane(
          motion: const DrawerMotion(),
          children: [
            SlidableAction(
              onPressed: (_) => _openAddSheet(context, editing: t),
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              icon: Icons.edit,
              label: 'Edit',
            ),
            SlidableAction(
              onPressed: (_) => tx.delete(t.id),
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              icon: Icons.delete,
              label: 'Delete',
            ),
          ],
        ),
        child: Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: color.withOpacity(.12),
              child: Icon(isRec ? Icons.arrow_downward : Icons.arrow_upward, color: color),
            ),
            title: Text(t.description, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(dateStr),
            trailing: Text(
              nf.format(t.amount),
              style: TextStyle(color: color, fontWeight: FontWeight.w900),
            ),
          ),
        ),
      ),
    );
  }

  Drawer _drawer() {
    return Drawer(
      child: ListView(
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(auth.username),
            accountEmail: const Text('example@mail.com'),
            currentAccountPicture: const CircleAvatar(child: Icon(Icons.person)),
          ),
          _item(Icons.home, 'home'.tr, () => Get.back()),
          _item(Icons.assessment, 'Reports', () => Get.toNamed(AppRoutes.reports)),
          _item(Icons.calendar_month, 'calendar'.tr, () => Get.toNamed(AppRoutes.calendar)),
          _item(Icons.note, 'notebook'.tr, () => Get.toNamed(AppRoutes.notebook)),
          _item(Icons.backup, 'backup_restore'.tr, () => Get.toNamed(AppRoutes.backup)),
          _item(Icons.settings, 'settings'.tr, () => Get.toNamed(AppRoutes.settings)),
          const Divider(),
          _item(Icons.logout, 'logout'.tr, () {
            Get.defaultDialog(
              title: 'logout'.tr,
              middleText: 'Are you sure?',
              textCancel: 'cancel'.tr,
              textConfirm: 'logout'.tr,
              onConfirm: () {
                auth.logout();
                Get.offAllNamed(AppRoutes.login);
              },
            );
          }),
        ],
      ),
    );
  }

  ListTile _item(IconData icon, String title, VoidCallback onTap) =>
      ListTile(leading: Icon(icon), title: Text(title), onTap: onTap);

  void _openAddSheet(BuildContext context, {TxType? type, TransactionModel? editing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => AddTransactionSheet(prefilledType: type, editing: editing),
    );
  }
}