import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/models/rental_record.dart';
import '../../core/services/rental_repository.dart';
import '../../core/services/settings_repository.dart';
import '../../core/utils/rental_logic.dart';
import '../../core/utils/whatsapp.dart';
import '../shared/app_theme.dart';
import '../shared/widgets.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _filter = 'all';
  String _search = '';

  final _repo = RentalRepository.instance;
  final _settingsRepo = SettingsRepository.instance;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppSettings>(
      valueListenable: _settingsRepo.settings,
      builder: (context, settings, _) {
        return ValueListenableBuilder<List<RentalRecord>>(
          valueListenable: _repo.rentals,
          builder: (context, allRentals, _) {
            final phoneCounts = _repo.phoneOccurrenceCounts();

            final active = allRentals.where((r) => !r.returned && computeStatus(r, settings.gracePeriodDays).status != RentalStatus.late).length;
            final late = allRentals.where((r) => computeStatus(r, settings.gracePeriodDays).status == RentalStatus.late).length;
            final revenue = allRentals.where((r) => !r.returned).fold<double>(0, (sum, r) => sum + r.totalPrice);
            final uniqueCustomers = allRentals.map((r) => r.clientPhone).toSet().length;
            final feesPending = allRentals.fold<double>(0, (sum, r) {
              final s = computeStatus(r, settings.gracePeriodDays);
              return s.status == RentalStatus.late ? sum + s.daysLate * settings.lateFeePerDay : sum;
            });
            final repeatCustomers = phoneCounts.values.where((c) => c > 1).length;

            var filtered = allRentals.where((r) {
              final status = computeStatus(r, settings.gracePeriodDays).status;
              final statusKey = status.name;
              if (_filter != 'all' && statusKey != _filter) return false;
              if (_search.isNotEmpty) {
                final q = _search.toLowerCase();
                if (!r.clientName.toLowerCase().contains(q) && !r.itemsDescription.toLowerCase().contains(q)) {
                  return false;
                }
              }
              return true;
            }).toList();

            filtered.sort((a, b) {
              const order = {'late': 0, 'due': 1, 'active': 2, 'returned': 3};
              final sa = computeStatus(a, settings.gracePeriodDays);
              final sb = computeStatus(b, settings.gracePeriodDays);
              final c = (order[sa.status.name] ?? 9).compareTo(order[sb.status.name] ?? 9);
              if (c != 0) return c;
              return sb.daysLate.compareTo(sa.daysLate);
            });

            return Scaffold(
              appBar: AppBar(
                title: const Text('لوحة التأجير — X . Lance'),
                actions: [
                  TextButton.icon(
                    onPressed: () => _showBulkReminderSheet(context, allRentals, settings),
                    icon: const Icon(Icons.campaign_outlined, color: AppColors.brassBright),
                    label: const Text('تنبيه جماعي للمتأخرين', style: TextStyle(color: AppColors.brassBright)),
                  ),
                  const SizedBox(width: 12),
                ],
              ),
              body: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  LayoutBuilder(builder: (context, constraints) {
                    final cols = constraints.maxWidth < 600 ? 2 : constraints.maxWidth < 900 ? 3 : 4;
                    return GridView.count(
                      crossAxisCount: cols,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 2.6,
                      children: [
                        KpiCard(value: revenue.toStringAsFixed(0), label: 'إجمالي قيمة التأجيرات النشطة'),
                        KpiCard(value: uniqueCustomers.toString(), label: 'عدد العملاء الفريدين'),
                        KpiCard(value: feesPending.toStringAsFixed(0), label: 'رسوم تأخير مستحقة حاليًا'),
                        KpiCard(value: repeatCustomers.toString(), label: 'عملاء دائمون'),
                      ],
                    );
                  }),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      _StatPill(label: 'نشط', value: active.toString()),
                      const SizedBox(width: 10),
                      _StatPill(label: 'متأخر', value: late.toString(), highlight: true),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _FilterTab(label: 'الكل', value: 'all', current: _filter, onTap: (v) => setState(() => _filter = v)),
                      _FilterTab(label: 'نشط', value: 'active', current: _filter, onTap: (v) => setState(() => _filter = v)),
                      _FilterTab(label: 'يستحق قريبًا', value: 'due', current: _filter, onTap: (v) => setState(() => _filter = v)),
                      _FilterTab(label: 'متأخر', value: 'late', current: _filter, onTap: (v) => setState(() => _filter = v)),
                      _FilterTab(label: 'تم الإرجاع', value: 'returned', current: _filter, onTap: (v) => setState(() => _filter = v)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    decoration: const InputDecoration(hintText: 'ابحث بالاسم أو الأصناف...', prefixIcon: Icon(Icons.search)),
                    onChanged: (v) => setState(() => _search = v),
                  ),
                  const SizedBox(height: 20),
                  if (filtered.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Text('لا توجد تأجيرات مطابقة لهذا الفلتر حاليًا.',
                            style: TextStyle(color: AppColors.chalkDim.withValues(alpha: 0.8))),
                      ),
                    )
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filtered.length,
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 440,
                        mainAxisExtent: 340,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemBuilder: (context, index) {
                        final r = filtered[index];
                        final isLoyal = (phoneCounts[r.clientPhone] ?? 0) > 1;
                        return RentalCard(
                          rental: r,
                          gracePeriodDays: settings.gracePeriodDays,
                          lateFeePerDay: settings.lateFeePerDay,
                          isLoyalCustomer: isLoyal,
                          onSendReminder: () => _sendReminder(r, settings),
                          onCopyMessage: () => _copyMessage(context, r, settings),
                          onMarkReturned: () => _repo.markReturned(r.id!),
                          onDelete: () => _confirmDelete(context, r),
                        );
                      },
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _sendReminder(RentalRecord r, AppSettings settings) async {
    final status = computeStatus(r, settings.gracePeriodDays);
    final message = buildReminderMessage(
      rental: r,
      daysLate: status.daysLate,
      shopName: settings.shopName,
      lateFeePerDay: settings.lateFeePerDay,
      template: settings.messageTemplate,
    );
    await openWhatsApp(r.clientPhone, message);
  }

  Future<void> _copyMessage(BuildContext context, RentalRecord r, AppSettings settings) async {
    final status = computeStatus(r, settings.gracePeriodDays);
    final message = buildReminderMessage(
      rental: r,
      daysLate: status.daysLate,
      shopName: settings.shopName,
      lateFeePerDay: settings.lateFeePerDay,
      template: settings.messageTemplate,
    );
    await Clipboard.setData(ClipboardData(text: message));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم نسخ نص الرسالة ✅')));
    }
  }

  Future<void> _confirmDelete(BuildContext context, RentalRecord r) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text('هل أنت متأكد من حذف تأجير "${r.clientName}"؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حذف')),
        ],
      ),
    );
    if (confirmed == true) {
      await _repo.deleteRental(r.id!);
    }
  }

  void _showBulkReminderSheet(BuildContext context, List<RentalRecord> allRentals, AppSettings settings) {
    final lateOnes = allRentals.where((r) => computeStatus(r, settings.gracePeriodDays).status == RentalStatus.late).toList()
      ..sort((a, b) => computeStatus(b, settings.gracePeriodDays).daysLate.compareTo(computeStatus(a, settings.gracePeriodDays).daysLate));

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.charcoal,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('تنبيه جماعي للمتأخرين', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              const Text('افتح رسالة كل عميل على واتساب بضغطة، وانتقل للي بعده.',
                  style: TextStyle(fontSize: 13, color: AppColors.chalkDim)),
              const SizedBox(height: 16),
              if (lateOnes.isEmpty)
                const Padding(padding: EdgeInsets.symmetric(vertical: 20), child: Text('لا يوجد عملاء متأخرون حاليًا 👏'))
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: lateOnes.length,
                    separatorBuilder: (_, __) => const Divider(height: 20),
                    itemBuilder: (_, i) {
                      final r = lateOnes[i];
                      final status = computeStatus(r, settings.gracePeriodDays);
                      return Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(r.clientName, style: const TextStyle(fontWeight: FontWeight.bold)),
                                Text('متأخر ${status.daysLate} يوم — ${r.itemsDescription}',
                                    style: const TextStyle(fontSize: 12, color: AppColors.chalkDim)),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () => _sendReminder(r, settings),
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2F4F3D), foregroundColor: const Color(0xFFDFF2E6)),
                            child: const Text('إرسال'),
                          ),
                        ],
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterTab extends StatelessWidget {
  final String label;
  final String value;
  final String current;
  final ValueChanged<String> onTap;
  const _FilterTab({required this.label, required this.value, required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final active = value == current;
    return InkWell(
      onTap: () => onTap(value),
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: active ? AppColors.brass : AppColors.charcoalLight,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: active ? AppColors.brass : AppColors.line),
        ),
        child: Text(label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: active ? AppColors.ink : AppColors.chalkDim,
            )),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;
  const _StatPill({required this.label, required this.value, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    final color = highlight ? AppColors.stampRed : AppColors.brassBright;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.charcoalLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Text('$label ', style: const TextStyle(fontSize: 12.5, color: AppColors.chalkDim)),
          Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
