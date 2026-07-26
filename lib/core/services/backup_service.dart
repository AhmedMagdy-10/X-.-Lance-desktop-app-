import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import '../database/db_helper.dart';
import 'rental_repository.dart';
import 'settings_repository.dart';

/// مسؤول عن تصدير كل بيانات المحل (عملاء + تأجيرات + إعدادات) لملف JSON واحد،
/// واستعادتها مرة أخرى في حالة تغيير الجهاز أو حدوث أي مشكلة.
class BackupService {
  BackupService._();
  static final BackupService instance = BackupService._();

  Future<String?> exportBackup() async {
    final db = await DbHelper.instance.database;
    final clients = await db.query('clients');
    final rentals = await db.query('rentals');
    final settingsRows = await db.query('app_settings');

    final backup = {
      'exported_at': DateTime.now().toIso8601String(),
      'clients': clients,
      'rentals': rentals,
      'settings': settingsRows,
    };

    final jsonStr = const JsonEncoder.withIndent('  ').convert(backup);
    final fileName = 'xlance-backup-${DateTime.now().toIso8601String().substring(0, 10)}.json';

    final savePath = await FilePicker.platform.saveFile(
      dialogTitle: 'اختر مكان حفظ النسخة الاحتياطية',
      fileName: fileName,
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    if (savePath == null) return null; // المستخدم لغى العملية

    final file = File(savePath.endsWith('.json') ? savePath : '$savePath.json');
    await file.writeAsString(jsonStr);
    return file.path;
  }

  /// يستبدل كل البيانات الحالية بمحتوى ملف نسخة احتياطية سابق.
  Future<bool> importBackup() async {
    final result = await FilePicker.platform.pickFiles(
      dialogTitle: 'اختر ملف النسخة الاحتياطية',
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (result == null || result.files.single.path == null) return false;

    final file = File(result.files.single.path!);
    final content = await file.readAsString();
    final data = jsonDecode(content) as Map<String, dynamic>;

    final db = await DbHelper.instance.database;
    await db.transaction((txn) async {
      await txn.delete('rentals');
      await txn.delete('clients');
      await txn.delete('app_settings');

      for (final row in (data['clients'] as List)) {
        await txn.insert('clients', Map<String, dynamic>.from(row));
      }
      for (final row in (data['rentals'] as List)) {
        await txn.insert('rentals', Map<String, dynamic>.from(row));
      }
      for (final row in (data['settings'] as List)) {
        await txn.insert('app_settings', Map<String, dynamic>.from(row));
      }
    });

    await RentalRepository.instance.refresh();
    await SettingsRepository.instance.init();
    return true;
  }
}
