import 'package:flutter/foundation.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../database/db_helper.dart';
import '../models/rental_record.dart';

/// المستودع المسؤول عن إعدادات المحل: اسم المحل، مهلة السماح، رسوم التأخير، ونص رسالة التذكير.
class SettingsRepository {
  SettingsRepository._();
  static final SettingsRepository instance = SettingsRepository._();

  final ValueNotifier<AppSettings> settings = ValueNotifier<AppSettings>(AppSettings.defaults);

  Future<void> init() async {
    final db = await DbHelper.instance.database;
    final rows = await db.query('app_settings');
    final map = {for (final row in rows) row['key'] as String: row['value'] as String};

    settings.value = AppSettings(
      shopName: map['shop_name'] ?? AppSettings.defaults.shopName,
      gracePeriodDays: int.tryParse(map['grace_period_days'] ?? '') ?? AppSettings.defaults.gracePeriodDays,
      lateFeePerDay: double.tryParse(map['late_fee_per_day'] ?? '') ?? AppSettings.defaults.lateFeePerDay,
      messageTemplate: map['message_template'] ?? AppSettings.defaults.messageTemplate,
    );
  }

  Future<void> save(AppSettings newSettings) async {
    final db = await DbHelper.instance.database;
    final entries = {
      'shop_name': newSettings.shopName,
      'grace_period_days': newSettings.gracePeriodDays.toString(),
      'late_fee_per_day': newSettings.lateFeePerDay.toString(),
      'message_template': newSettings.messageTemplate,
    };
    for (final entry in entries.entries) {
      await db.insert(
        'app_settings',
        {'key': entry.key, 'value': entry.value},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    settings.value = newSettings;
  }
}
