import 'package:intl/intl.dart';
import '../models/rental_record.dart';

/// نتيجة حساب حالة عملية التأجير: الحالة نفسها + عدد أيام التأخير (لو متأخر).
class StatusResult {
  final RentalStatus status;
  final int daysLate;
  const StatusResult(this.status, this.daysLate);
}

/// يحسب حالة التأجير الحالية بناءً على تاريخ اليوم، وتاريخ الاستحقاق، ومهلة السماح.
StatusResult computeStatus(RentalRecord r, int gracePeriodDays) {
  if (r.returned) return const StatusResult(RentalStatus.returned, 0);

  final today = DateTime.now();
  final todayOnly = DateTime(today.year, today.month, today.day);
  final dueOnly = DateTime(r.dueDate.year, r.dueDate.month, r.dueDate.day);

  final diffDays = todayOnly.difference(dueOnly).inDays;

  if (diffDays > gracePeriodDays) {
    return StatusResult(RentalStatus.late, diffDays - gracePeriodDays);
  }
  if (diffDays >= -2) {
    return const StatusResult(RentalStatus.due, 0);
  }
  return const StatusResult(RentalStatus.active, 0);
}

String statusLabel(RentalStatus status) {
  switch (status) {
    case RentalStatus.active:
      return 'نشط';
    case RentalStatus.due:
      return 'يستحق قريبًا';
    case RentalStatus.late:
      return 'متأخر';
    case RentalStatus.returned:
      return 'تم الإرجاع';
  }
}

/// تنسيق التاريخ بالعربي، مثال: "23 يوليو 2026"
/// ملحوظة: لازم يتم استدعاء initializeDateFormatting('ar') في main() قبل استخدام هذه الدالة.
String formatDateAr(DateTime date) {
  try {
    return DateFormat('d MMMM y', 'ar').format(date);
  } catch (_) {
    // fallback لو بيانات اللغة العربية لسه متحملتش لأي سبب
    const months = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

/// يحوّل رقم الهاتف المحلي (01xxxxxxxxx) لصيغة دولية بدون علامات (201xxxxxxxxx)
/// عشان يتظبط مع رابط واتساب wa.me
String normalizePhone(String phone) {
  final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.startsWith('20')) return digits;
  if (digits.startsWith('0')) return '20${digits.substring(1)}';
  return '20$digits';
}
