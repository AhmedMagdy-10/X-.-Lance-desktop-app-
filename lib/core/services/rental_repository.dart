import 'package:flutter/foundation.dart';
import '../database/db_helper.dart';
import '../models/rental_record.dart';

/// المستودع المسؤول عن كل عمليات القراءة والكتابة الخاصة بالعملاء والتأجيرات.
/// يعتمد على [ValueNotifier] بسيط عشان الشاشات تتحدث تلقائيًا لحظة أي تغيير،
/// من غير الحاجة لأي مكتبة إدارة حالة خارجية.
class RentalRepository {
  RentalRepository._();
  static final RentalRepository instance = RentalRepository._();

  final ValueNotifier<List<RentalRecord>> rentals = ValueNotifier<List<RentalRecord>>([]);

  Future<void> init() async {
    await refresh();
  }

  Future<void> refresh() async {
    final db = await DbHelper.instance.database;
    final rows = await db.rawQuery('''
      SELECT
        rentals.*,
        clients.name AS client_name,
        clients.phone AS client_phone
      FROM rentals
      INNER JOIN clients ON clients.id = rentals.client_id
      ORDER BY rentals.created_at DESC
    ''');
    rentals.value = rows.map(RentalRecord.fromJoinRow).toList();
  }

  /// يبحث عن عميل بنفس رقم الهاتف، ولو مش موجود ينشئ سجل جديد له.
  /// بيرجع id العميل في الحالتين.
  Future<int> _findOrCreateClient(String name, String phone) async {
    final db = await DbHelper.instance.database;
    final existing = await db.query('clients', where: 'phone = ?', whereArgs: [phone], limit: 1);
    if (existing.isNotEmpty) {
      // تحديث الاسم لو اتغير (مثلاً كتابة أدق للاسم في مرة تانية)
      await db.update('clients', {'name': name}, where: 'id = ?', whereArgs: [existing.first['id']]);
      return existing.first['id'] as int;
    }
    return db.insert('clients', {
      'name': name,
      'phone': phone,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> addRental({
    required String clientName,
    required String clientPhone,
    required bool hasJacket,
    String? jacketSize,
    required bool hasShirt,
    String? shirtSize,
    required bool hasPants,
    String? pantsSize,
    required DateTime orderDate,
    required DateTime dueDate,
    required double totalPrice,
    required double paidAmount,
    String? notes,
  }) async {
    final db = await DbHelper.instance.database;
    final clientId = await _findOrCreateClient(clientName.trim(), clientPhone.trim());

    final record = RentalRecord(
      clientId: clientId,
      clientName: clientName.trim(),
      clientPhone: clientPhone.trim(),
      hasJacket: hasJacket,
      jacketSize: jacketSize,
      hasShirt: hasShirt,
      shirtSize: shirtSize,
      hasPants: hasPants,
      pantsSize: pantsSize,
      orderDate: orderDate,
      dueDate: dueDate,
      totalPrice: totalPrice,
      paidAmount: paidAmount,
      returned: false,
      notes: notes,
      createdAt: DateTime.now(),
    );

    await db.insert('rentals', record.toDbMap());
    await refresh();
  }

  Future<void> markReturned(int rentalId) async {
    final db = await DbHelper.instance.database;
    await db.update(
      'rentals',
      {'returned': 1, 'returned_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [rentalId],
    );
    await refresh();
  }

  Future<void> updatePayment(int rentalId, double paidAmount) async {
    final db = await DbHelper.instance.database;
    await db.update('rentals', {'paid_amount': paidAmount}, where: 'id = ?', whereArgs: [rentalId]);
    await refresh();
  }

  Future<void> deleteRental(int rentalId) async {
    final db = await DbHelper.instance.database;
    await db.delete('rentals', where: 'id = ?', whereArgs: [rentalId]);
    await refresh();
  }

  /// عدد التأجيرات لكل رقم هاتف — يُستخدم لتمييز "العميل الدائم" في الواجهة.
  Map<String, int> phoneOccurrenceCounts() {
    final counts = <String, int>{};
    for (final r in rentals.value) {
      counts[r.clientPhone] = (counts[r.clientPhone] ?? 0) + 1;
    }
    return counts;
  }
}
