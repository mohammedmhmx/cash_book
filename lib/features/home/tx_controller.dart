import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:get/get.dart';
import '../../core/db_helper.dart';
import '../../models/transaction_model.dart';

enum TypeFilter { all, date, received, paid }

enum SortOrder { asc, desc }

class TxController extends GetxController {
  final _db = DBHelper.i;

  final typeFilter = TypeFilter.all.obs;
  final sortOrder = SortOrder.desc.obs;
  final dateRange = Rxn<DateTimeRange>();

  final txList = <TransactionModel>[].obs;

  @override
  void onInit() {
    load();
    super.onInit();
  }

  Future<void> load() async {
    final d = await _db.db;
    final rows = await d.query('transactions');
    txList.assignAll(rows.map(TransactionModel.fromMap));
  }

  List<TransactionModel> get filtered {
    var list = txList.toList();

    if (typeFilter.value == TypeFilter.received) {
      list = list.where((t) => t.type == TxType.received).toList();
    } else if (typeFilter.value == TypeFilter.paid) {
      list = list.where((t) => t.type == TxType.paid).toList();
    }

    final r = dateRange.value;
    if (typeFilter.value == TypeFilter.date && r != null) {
      final start = DateTime(r.start.year, r.start.month, r.start.day);
      final end = DateTime(r.end.year, r.end.month, r.end.day, 23, 59, 59);
      list = list
          .where((t) => !t.date.isBefore(start) && !t.date.isAfter(end))
          .toList();
    }

    final asc = sortOrder.value == SortOrder.asc;
    list.sort(
      (a, b) => asc ? a.date.compareTo(b.date) : b.date.compareTo(a.date),
    );
    return list;
  }

  double get totalReceived => filtered
      .where((t) => t.type == TxType.received)
      .fold(0.0, (s, t) => s + t.amount);

  double get totalPaid => filtered
      .where((t) => t.type == TxType.paid)
      .fold(0.0, (s, t) => s + t.amount);

  double get balance => totalReceived - totalPaid;

  void setType(TypeFilter f) {
    typeFilter.value = f;
    if (f != TypeFilter.date) dateRange.value = null;
  }

  void setSort(SortOrder o) => sortOrder.value = o;

  void clearFilters() {
    typeFilter.value = TypeFilter.all;
    dateRange.value = null;
  }

  Future<void> add(TransactionModel t) async {
    final d = await _db.db;
    await d.insert(
      'transactions',
      t.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    txList.add(t);
  }

  Future<void> delete(String id) async {
    final d = await _db.db;
    await d.delete('transactions', where: 'id=?', whereArgs: [id]);
    txList.removeWhere((e) => e.id == id);
  }

  Future<void> updateTx(TransactionModel t) async {
    final d = await _db.db;
    await d.update('transactions', t.toMap(), where: 'id=?', whereArgs: [t.id]);

    final i = txList.indexWhere((e) => e.id == t.id);
    if (i != -1) txList[i] = t;
  }
}
