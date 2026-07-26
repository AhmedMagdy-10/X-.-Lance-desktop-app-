import 'package:flutter/material.dart';
import '../../core/services/rental_repository.dart';
import '../shared/app_theme.dart';

class AddRentalScreen extends StatefulWidget {
  const AddRentalScreen({super.key});

  @override
  State<AddRentalScreen> createState() => _AddRentalScreenState();
}

class _AddRentalScreenState extends State<AddRentalScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _paidCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  bool _hasJacket = true;
  final _jacketSizeCtrl = TextEditingController();
  bool _hasShirt = false;
  final _shirtSizeCtrl = TextEditingController();
  bool _hasPants = false;
  final _pantsSizeCtrl = TextEditingController();

  DateTime _orderDate = DateTime.now();
  DateTime _dueDate = DateTime.now().add(const Duration(days: 3));

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _priceCtrl.dispose();
    _paidCtrl.dispose();
    _notesCtrl.dispose();
    _jacketSizeCtrl.dispose();
    _shirtSizeCtrl.dispose();
    _pantsSizeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إضافة عملية تأجير')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              padding: const EdgeInsets.all(26),
              decoration: BoxDecoration(
                color: AppColors.charcoal,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.line),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle('بيانات العميل'),
                    const SizedBox(height: 14),
                    Row(children: [
                      Expanded(
                        child: TextFormField(
                          controller: _nameCtrl,
                          decoration: const InputDecoration(labelText: 'اسم العميل'),
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _phoneCtrl,
                          decoration: const InputDecoration(labelText: 'رقم الهاتف (واتساب)'),
                          keyboardType: TextInputType.phone,
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
                        ),
                      ),
                    ]),
                    const SizedBox(height: 26),

                    _sectionTitle('الأصناف المؤجرة'),
                    const SizedBox(height: 6),
                    const Text('اختر أي عنصر تم تأجيره — يمكن تأجير القميص أو البنطلون فقط بدون باقي البدلة.',
                        style: TextStyle(fontSize: 12.5, color: AppColors.chalkDim)),
                    const SizedBox(height: 14),
                    _itemRow('الجاكيت (البدلة)', _hasJacket, (v) => setState(() => _hasJacket = v), _jacketSizeCtrl),
                    const SizedBox(height: 10),
                    _itemRow('القميص', _hasShirt, (v) => setState(() => _hasShirt = v), _shirtSizeCtrl),
                    const SizedBox(height: 10),
                    _itemRow('البنطلون', _hasPants, (v) => setState(() => _hasPants = v), _pantsSizeCtrl),
                    const SizedBox(height: 26),

                    _sectionTitle('المواعيد والدفع'),
                    const SizedBox(height: 14),
                    Row(children: [
                      Expanded(child: _dateField('تاريخ الاستلام', _orderDate, (d) => setState(() => _orderDate = d))),
                      const SizedBox(width: 16),
                      Expanded(child: _dateField('تاريخ الإرجاع المستحق', _dueDate, (d) => setState(() => _dueDate = d))),
                    ]),
                    const SizedBox(height: 16),
                    Row(children: [
                      Expanded(
                        child: TextFormField(
                          controller: _priceCtrl,
                          decoration: const InputDecoration(labelText: 'قيمة التأجير (جنيه)'),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _paidCtrl,
                          decoration: const InputDecoration(labelText: 'المبلغ المدفوع الآن (جنيه)'),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ]),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _notesCtrl,
                      decoration: const InputDecoration(labelText: 'ملاحظات (اختياري)'),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 26),
                    Row(
                      children: [
                        ElevatedButton(onPressed: _submit, child: const Text('حفظ التأجير')),
                        const SizedBox(width: 12),
                        OutlinedButton(onPressed: _resetForm, child: const Text('إفراغ الحقول')),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) => Text(text, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold, color: AppColors.brassBright));

  Widget _itemRow(String label, bool checked, ValueChanged<bool> onChanged, TextEditingController sizeCtrl) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Checkbox(value: checked, onChanged: (v) => onChanged(v ?? false), activeColor: AppColors.brass),
          Expanded(flex: 2, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
          Expanded(
            flex: 3,
            child: TextField(
              controller: sizeCtrl,
              enabled: checked,
              decoration: const InputDecoration(labelText: 'المقاس / الوصف', isDense: true),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dateField(String label, DateTime value, ValueChanged<DateTime> onPicked) {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: value,
          firstDate: DateTime(2020),
          lastDate: DateTime(2100),
        );
        if (picked != null) onPicked(picked);
      },
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Text('${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}'),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_hasJacket && !_hasShirt && !_hasPants) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اختر صنف واحد على الأقل تم تأجيره')));
      return;
    }

    await RentalRepository.instance.addRental(
      clientName: _nameCtrl.text,
      clientPhone: _phoneCtrl.text,
      hasJacket: _hasJacket,
      jacketSize: _jacketSizeCtrl.text.trim().isEmpty ? null : _jacketSizeCtrl.text.trim(),
      hasShirt: _hasShirt,
      shirtSize: _shirtSizeCtrl.text.trim().isEmpty ? null : _shirtSizeCtrl.text.trim(),
      hasPants: _hasPants,
      pantsSize: _pantsSizeCtrl.text.trim().isEmpty ? null : _pantsSizeCtrl.text.trim(),
      orderDate: _orderDate,
      dueDate: _dueDate,
      totalPrice: double.tryParse(_priceCtrl.text) ?? 0,
      paidAmount: double.tryParse(_paidCtrl.text) ?? 0,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم تسجيل تأجير جديد لـ ${_nameCtrl.text} ✅')));
      _resetForm();
    }
  }

  void _resetForm() {
    _nameCtrl.clear();
    _phoneCtrl.clear();
    _priceCtrl.clear();
    _paidCtrl.clear();
    _notesCtrl.clear();
    _jacketSizeCtrl.clear();
    _shirtSizeCtrl.clear();
    _pantsSizeCtrl.clear();
    setState(() {
      _hasJacket = true;
      _hasShirt = false;
      _hasPants = false;
      _orderDate = DateTime.now();
      _dueDate = DateTime.now().add(const Duration(days: 3));
    });
  }
}
