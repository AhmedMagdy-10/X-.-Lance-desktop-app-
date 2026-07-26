import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'core/services/rental_repository.dart';
import 'core/services/settings_repository.dart';
import 'ui/app_shell.dart';
import 'ui/shared/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // تفعيل SQLite لسطح المكتب (ويندوز / لينكس / ماك) عن طريق sqflite_common_ffi
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  // تحميل بيانات تنسيق التاريخ بالعربي
  await initializeDateFormatting('ar');

  // تجهيز قاعدة البيانات والمستودعات قبل تشغيل الواجهة
  await RentalRepository.instance.init();
  await SettingsRepository.instance.init();

  runApp(const XLanceApp());
}

class XLanceApp extends StatelessWidget {
  const XLanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'X . Lance — نظام إدارة التأجير',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const AppShell(),
    );
  }
}
