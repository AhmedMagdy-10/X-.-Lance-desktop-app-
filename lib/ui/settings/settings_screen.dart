import 'package:flutter/material.dart';
import '../../core/models/rental_record.dart';
import '../../core/services/backup_service.dart';
import '../../core/services/settings_repository.dart';
import '../shared/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _shopNameCtrl = TextEditingController();
  final _graceCtrl = TextEditingController();
  final _feeCtrl = TextEditingController();
  final _templateCtrl = TextEditingController();
  final _templateFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    final s = SettingsRepository.instance.settings.value;
    _shopNameCtrl.text = s.shopName;
    _graceCtrl.text = s.gracePeriodDays.toString();
    _feeCtrl.text = s.lateFeePerDay.toStringAsFixed(0);
    _templateCtrl.text = s.messageTemplate;
  }

  @override
  void dispose() {
    _shopNameCtrl.dispose();
    _graceCtrl.dispose();
    _feeCtrl.dispose();
    _templateCtrl.dispose();
    _templateFocus.dispose();
    super.dispose();
  }

  void _insertTag(String tag) {
    final text = _templateCtrl.text;
    final selection = _templateCtrl.selection;
    final start = selection.start >= 0 ? selection.start : text.length;
    final end = selection.end >= 0 ? selection.end : text.length;
    final newText = text.replaceRange(start, end, tag);
    _templateCtrl.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: start + tag.length),
    );
    _templateFocus.requestFocus();
  }

  Future<void> _save() async {
    final newSettings = AppSettings(
      shopName: _shopNameCtrl.text.trim().isEmpty ? 'X . Lance' : _shopNameCtrl.text.trim(),
      gracePeriodDays: int.tryParse(_graceCtrl.text) ?? 0,
      lateFeePerDay: double.tryParse(_feeCtrl.text) ?? 0,
      messageTemplate: _templateCtrl.text,
    );
    await SettingsRepository.instance.save(newSettings);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ الإعدادات ✅')));
    }
  }

  Future<void> _exportBackup() async {
    final path = await BackupService.instance.exportBackup();
    if (!mounted) return;
    if (path != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم حفظ النسخة الاحتياطية في: $path')));
    }
  }

  Future<void> _importBackup() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('استعادة نسخة احتياطية'),
        content: const Text('سيتم استبدال كل البيانات الحالية بمحتوى الملف المختار. هل تريد المتابعة؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('متابعة')),
        ],
      ),
    );
    if (confirmed != true) return;

    final ok = await BackupService.instance.importBackup();
    if (!mounted) return;
    if (ok) {
      final s = SettingsRepository.instance.settings.value;
      setState(() {
        _shopNameCtrl.text = s.shopName;
        _graceCtrl.text = s.gracePeriodDays.toString();
        _feeCtrl.text = s.lateFeePerDay.toStringAsFixed(0);
        _templateCtrl.text = s.messageTemplate;
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم استعادة النسخة الاحتياطية ✅')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tags = {
      '{name}': 'الاسم',
      '{items}': 'الأصناف',
      '{due_date}': 'تاريخ الاستحقاق',
      '{days}': 'أيام التأخير',
      '{fee}': 'الرسوم',
      '{shop}': 'اسم المحل',
    };

    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(26),
                  decoration: BoxDecoration(
                    color: AppColors.charcoal,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('رسالة التذكير وإعدادات المحل', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 18),
                      TextField(controller: _shopNameCtrl, decoration: const InputDecoration(labelText: 'اسم المحل الظاهر في الرسالة')),
                      const SizedBox(height: 14),
                      Row(children: [
                        Expanded(
                          child: TextField(
                            controller: _graceCtrl,
                            decoration: const InputDecoration(labelText: 'مهلة السماح (أيام)'),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: TextField(
                            controller: _feeCtrl,
                            decoration: const InputDecoration(labelText: 'رسوم التأخير لكل يوم (جنيه)'),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ]),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _templateCtrl,
                        focusNode: _templateFocus,
                        decoration: const InputDecoration(labelText: 'نص رسالة التذكير'),
                        maxLines: 7,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: tags.entries.map((e) {
                          return ActionChip(
                            label: Text('${e.key} ${e.value}', style: const TextStyle(fontSize: 11.5)),
                            backgroundColor: AppColors.ink,
                            side: const BorderSide(color: AppColors.line),
                            labelStyle: const TextStyle(color: AppColors.brassBright),
                            onPressed: () => _insertTag(e.key),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 22),
                      ElevatedButton(onPressed: _save, child: const Text('حفظ الإعدادات')),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.charcoal,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('نسخة احتياطية من البيانات', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      const Text(
                        'البيانات محفوظة على هذا الجهاز فقط داخل ملف قاعدة بيانات محلي. صدّر نسخة احتياطية بشكل دوري.',
                        style: TextStyle(fontSize: 13, color: AppColors.chalkDim),
                      ),
                      const SizedBox(height: 16),
                      Wrap(spacing: 10, runSpacing: 10, children: [
                        ElevatedButton.icon(onPressed: _exportBackup, icon: const Icon(Icons.download, size: 18), label: const Text('تصدير نسخة احتياطية')),
                        OutlinedButton.icon(onPressed: _importBackup, icon: const Icon(Icons.upload, size: 18), label: const Text('استعادة نسخة احتياطية')),
                      ]),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    '⚠️ واتساب لا يسمح بإرسال الرسائل تلقائيًا بدون تفاعل من المستخدم. النظام يجهّز الرسالة كاملة ويفتح واتساب '
                    'على رقم العميل مباشرة، وكل ما تحتاجه هو ضغطة "إرسال" واحدة. للإرسال التلقائي الكامل بدون أي تدخل، '
                    'يلزم الربط مع WhatsApp Business API مع سيرفر خلفي.',
                    style: TextStyle(fontSize: 12, color: AppColors.chalkDim, height: 1.8),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
