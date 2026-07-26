import 'package:flutter/material.dart';
import '../../core/models/rental_record.dart';
import '../../core/utils/rental_logic.dart';
import 'app_theme.dart';

class KpiCard extends StatelessWidget {
  final String value;
  final String label;
  const KpiCard({super.key, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.charcoal,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.brassBright)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12.5, color: AppColors.chalkDim)),
        ],
      ),
    );
  }
}

Color statusColor(RentalStatus status) {
  switch (status) {
    case RentalStatus.active:
      return AppColors.stampGreen;
    case RentalStatus.due:
      return AppColors.amber;
    case RentalStatus.late:
      return AppColors.stampRed;
    case RentalStatus.returned:
      return AppColors.chalkDim;
  }
}

class StatusBadge extends StatelessWidget {
  final RentalStatus status;
  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final color = statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(statusLabel(status), style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}

class RentalCard extends StatelessWidget {
  final RentalRecord rental;
  final int gracePeriodDays;
  final double lateFeePerDay;
  final bool isLoyalCustomer;
  final VoidCallback onSendReminder;
  final VoidCallback onCopyMessage;
  final VoidCallback onMarkReturned;
  final VoidCallback onDelete;

  const RentalCard({
    super.key,
    required this.rental,
    required this.gracePeriodDays,
    required this.lateFeePerDay,
    required this.isLoyalCustomer,
    required this.onSendReminder,
    required this.onCopyMessage,
    required this.onMarkReturned,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final result = computeStatus(rental, gracePeriodDays);
    final fee = result.daysLate * lateFeePerDay;
    final remaining = rental.remainingAmount;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.charcoal,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(rental.clientName,
                              style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis),
                        ),
                        if (isLoyalCustomer) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [AppColors.brassBright, AppColors.brassDark]),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text('⭐ عميل دائم',
                                style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: AppColors.ink)),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(rental.itemsDescription,
                        style: const TextStyle(fontSize: 12, color: AppColors.brassBright)),
                  ],
                ),
              ),
              StatusBadge(status: result.status),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 20,
            runSpacing: 8,
            children: [
              _MetaItem(label: 'الهاتف', value: rental.clientPhone),
              _MetaItem(label: 'الاستلام', value: formatDateAr(rental.orderDate)),
              _MetaItem(label: 'الإرجاع المستحق', value: formatDateAr(rental.dueDate)),
              _MetaItem(label: 'قيمة التأجير', value: '${rental.totalPrice.toStringAsFixed(0)} جنيه'),
              _MetaItem(label: 'المدفوع', value: '${rental.paidAmount.toStringAsFixed(0)} جنيه'),
              _MetaItem(label: 'المتبقي', value: '${remaining.toStringAsFixed(0)} جنيه'),
            ],
          ),
          if (result.status == RentalStatus.late) ...[
            const SizedBox(height: 10),
            Text('رسوم التأخير حتى الآن: ${fee.toStringAsFixed(0)} جنيه (${result.daysLate} يوم)',
                style: const TextStyle(color: AppColors.stampRed, fontWeight: FontWeight.w600, fontSize: 13)),
          ],
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (!rental.returned)
                ElevatedButton.icon(
                  onPressed: onSendReminder,
                  icon: const Icon(Icons.send, size: 16),
                  label: const Text('تذكير واتساب'),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2F4F3D), foregroundColor: const Color(0xFFDFF2E6)),
                ),
              OutlinedButton(onPressed: onCopyMessage, child: const Text('نسخ الرسالة')),
              if (!rental.returned)
                OutlinedButton(onPressed: onMarkReturned, child: const Text('تم الإرجاع')),
              OutlinedButton(
                onPressed: onDelete,
                style: OutlinedButton.styleFrom(foregroundColor: AppColors.stampRed, side: const BorderSide(color: AppColors.stampRed)),
                child: const Text('حذف'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  final String label;
  final String value;
  const _MetaItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11.5, color: AppColors.chalkDim)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
