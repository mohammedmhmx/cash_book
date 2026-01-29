import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/transaction_model.dart';

class ExportService {
  Future<File> exportPdf(List<TransactionModel> list) async {
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        build: (_) => pw.Column(
          children: [
            pw.Text('Cash Book Export'),
            pw.SizedBox(height: 12),
            ...list.map(
              (t) => pw.Text(
                '${t.date.toString().split(" ").first} - ${t.type.name} - ${t.amount} - ${t.description}',
              ),
            ),
          ],
        ),
      ),
    );

    final dir = await getTemporaryDirectory();
    final f = File('${dir.path}/cash_book.pdf');
    await f.writeAsBytes(await doc.save());
    return f;
  }

  Future<File> exportExcel(List<TransactionModel> list) async {
    final excel = Excel.createExcel();
    final sheet = excel['Transactions'];

    // Header (excel package expects CellValue?)
    sheet.appendRow([
      TextCellValue('Date'),
      TextCellValue('Type'),
      TextCellValue('Amount'),
      TextCellValue('Description'),
      TextCellValue('Category'),
      TextCellValue('Notes'),
    ]);

    for (final t in list) {
      sheet.appendRow([
        TextCellValue(t.date.toString().split(' ').first),
        TextCellValue(t.type.name),
        DoubleCellValue(t.amount),
        TextCellValue(t.description),
        TextCellValue(t.category),
        TextCellValue(t.notes ?? ''),
      ]);
    }

    final dir = await getTemporaryDirectory();
    final f = File('${dir.path}/cash_book.xlsx');

    final bytes = excel.save();
    if (bytes == null) {
      throw Exception('Failed to generate Excel file');
    }

    await f.writeAsBytes(bytes);
    return f;
  }

  Future<void> printPdf(File pdfFile) async {
    await Printing.layoutPdf(onLayout: (_) async => pdfFile.readAsBytes());
  }
}