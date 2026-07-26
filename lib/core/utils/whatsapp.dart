import 'package:url_launcher/url_launcher.dart';
import '../models/rental_record.dart';
import 'rental_logic.dart';

/// يبني نص رسالة التذكير بناءً على القالب المحفوظ في الإعدادات،
/// ويستبدل الوسوم {name} {items} {due_date} {days} {fee} {shop} بالقيم الفعلية.
String buildReminderMessage({
  required RentalRecord rental,
  required int daysLate,
  required String shopName,
  required double lateFeePerDay,
  required String template,
}) {
  final fee = daysLate * lateFeePerDay;
  return template
      .replaceAll('{name}', rental.clientName)
      .replaceAll('{items}', rental.itemsDescription)
      .replaceAll('{due_date}', formatDateAr(rental.dueDate))
      .replaceAll('{days}', daysLate.toString())
      .replaceAll('{fee}', fee.toStringAsFixed(0))
      .replaceAll('{shop}', shopName);
}

/// يبني رابط واتساب جاهز (wa.me) برقم العميل والرسالة المُجهّزة.
Uri buildWaLink(String phone, String message) {
  final normalized = normalizePhone(phone);
  return Uri.parse('https://wa.me/$normalized?text=${Uri.encodeComponent(message)}');
}

/// يفتح واتساب (تطبيق سطح المكتب أو الويب) على المتصفح الافتراضي مع الرسالة الجاهزة.
/// ملحوظة مهمة: واتساب لا يسمح بالإرسال التلقائي الكامل بدون تفاعل من المستخدم؛
/// هذا يفتح المحادثة بالرسالة جاهزة، ويحتاج ضغطة "إرسال" واحدة من المستخدم.
Future<bool> openWhatsApp(String phone, String message) async {
  final uri = buildWaLink(phone, message);
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}
