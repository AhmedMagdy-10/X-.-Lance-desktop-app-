/// حالة عملية التأجير
enum RentalStatus { active, due, late, returned }

/// يمثل صف كامل من جدول التأجير مع بيانات العميل المرتبط به.
/// كل عنصر (جاكيت / قميص / بنطلون) اختياري ومستقل، وله "مقاس" وصفي فقط
/// (مش كود من المخزون) لأن مفيش مخزون مرقّم في هذا المحل.
class RentalRecord {
  final int? id;
  final int clientId;
  final String clientName;
  final String clientPhone;

  final bool hasJacket;
  final String? jacketSize;

  final bool hasShirt;
  final String? shirtSize;

  final bool hasPants;
  final String? pantsSize;

  final DateTime orderDate;
  final DateTime dueDate;

  final double totalPrice;
  final double paidAmount;

  final bool returned;
  final DateTime? returnedAt;

  final String? notes;
  final DateTime createdAt;

  const RentalRecord({
    this.id,
    required this.clientId,
    required this.clientName,
    required this.clientPhone,
    required this.hasJacket,
    this.jacketSize,
    required this.hasShirt,
    this.shirtSize,
    required this.hasPants,
    this.pantsSize,
    required this.orderDate,
    required this.dueDate,
    required this.totalPrice,
    required this.paidAmount,
    required this.returned,
    this.returnedAt,
    this.notes,
    required this.createdAt,
  });

  double get remainingAmount => totalPrice - paidAmount;

  /// وصف مختصر للأصناف المؤجرة، مثال: "جاكيت (48) - بنطلون (36)"
  String get itemsDescription {
    final parts = <String>[];
    if (hasJacket) parts.add('جاكيت${jacketSize != null && jacketSize!.isNotEmpty ? " ($jacketSize)" : ""}');
    if (hasShirt) parts.add('قميص${shirtSize != null && shirtSize!.isNotEmpty ? " ($shirtSize)" : ""}');
    if (hasPants) parts.add('بنطلون${pantsSize != null && pantsSize!.isNotEmpty ? " ($pantsSize)" : ""}');
    return parts.isEmpty ? 'لا يوجد أصناف' : parts.join(' - ');
  }

  RentalRecord copyWith({
    int? id,
    bool? returned,
    DateTime? returnedAt,
    double? paidAmount,
  }) {
    return RentalRecord(
      id: id ?? this.id,
      clientId: clientId,
      clientName: clientName,
      clientPhone: clientPhone,
      hasJacket: hasJacket,
      jacketSize: jacketSize,
      hasShirt: hasShirt,
      shirtSize: shirtSize,
      hasPants: hasPants,
      pantsSize: pantsSize,
      orderDate: orderDate,
      dueDate: dueDate,
      totalPrice: totalPrice,
      paidAmount: paidAmount ?? this.paidAmount,
      returned: returned ?? this.returned,
      returnedAt: returnedAt ?? this.returnedAt,
      notes: notes,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toDbMap() {
    return {
      'client_id': clientId,
      'has_jacket': hasJacket ? 1 : 0,
      'jacket_size': jacketSize,
      'has_shirt': hasShirt ? 1 : 0,
      'shirt_size': shirtSize,
      'has_pants': hasPants ? 1 : 0,
      'pants_size': pantsSize,
      'order_date': orderDate.toIso8601String(),
      'due_date': dueDate.toIso8601String(),
      'total_price': totalPrice,
      'paid_amount': paidAmount,
      'returned': returned ? 1 : 0,
      'returned_at': returnedAt?.toIso8601String(),
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  static RentalRecord fromJoinRow(Map<String, dynamic> row) {
    return RentalRecord(
      id: row['id'] as int,
      clientId: row['client_id'] as int,
      clientName: row['client_name'] as String,
      clientPhone: row['client_phone'] as String,
      hasJacket: (row['has_jacket'] as int) == 1,
      jacketSize: row['jacket_size'] as String?,
      hasShirt: (row['has_shirt'] as int) == 1,
      shirtSize: row['shirt_size'] as String?,
      hasPants: (row['has_pants'] as int) == 1,
      pantsSize: row['pants_size'] as String?,
      orderDate: DateTime.parse(row['order_date'] as String),
      dueDate: DateTime.parse(row['due_date'] as String),
      totalPrice: (row['total_price'] as num).toDouble(),
      paidAmount: (row['paid_amount'] as num).toDouble(),
      returned: (row['returned'] as int) == 1,
      returnedAt: row['returned_at'] != null ? DateTime.parse(row['returned_at'] as String) : null,
      notes: row['notes'] as String?,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }
}

class Client {
  final int? id;
  final String name;
  final String phone;
  final DateTime createdAt;

  const Client({this.id, required this.name, required this.phone, required this.createdAt});
}

class AppSettings {
  final String shopName;
  final int gracePeriodDays;
  final double lateFeePerDay;
  final String messageTemplate;

  const AppSettings({
    required this.shopName,
    required this.gracePeriodDays,
    required this.lateFeePerDay,
    required this.messageTemplate,
  });

  static const defaults = AppSettings(
    shopName: 'X . Lance',
    gracePeriodDays: 0,
    lateFeePerDay: 50,
    messageTemplate:
        'السلام عليكم {name} 🎩\n'
        'نود تذكيركم بأن موعد إرجاع ({items}) في {shop} كان بتاريخ {due_date}، وقد مضى عليه {days} يوم.\n'
        'يرجى التكرم بإرجاعها في أقرب وقت ممكن لتجنب رسوم التأخير المتراكمة ({fee} جنيه حتى الآن).\n'
        'نشكر تفهمكم وتعاونكم معنا 🙏',
  );

  AppSettings copyWith({
    String? shopName,
    int? gracePeriodDays,
    double? lateFeePerDay,
    String? messageTemplate,
  }) {
    return AppSettings(
      shopName: shopName ?? this.shopName,
      gracePeriodDays: gracePeriodDays ?? this.gracePeriodDays,
      lateFeePerDay: lateFeePerDay ?? this.lateFeePerDay,
      messageTemplate: messageTemplate ?? this.messageTemplate,
    );
  }
}
