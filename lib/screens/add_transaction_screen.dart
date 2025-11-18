import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:quan_ly_chi_tieu_firebase/models/transaction.dart' as model;
import 'package:quan_ly_chi_tieu_firebase/providers/transaction_provider.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  late double _amount = 0;
  late String _description = '';
  late DateTime _date = DateTime.now();
  late String _category = 'Ăn uống';
  late bool _isExpense = true;

  final List<String> _categories = ['Ăn uống', 'Giao thông', 'Giải trí', 'Mua sắm', 'Học tập', 'Khác'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thêm giao dịch')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Số tiền (₫)', prefixIcon: Icon(Icons.attach_money)),
                keyboardType: TextInputType.number,
                validator: (v) {
                  final num = double.tryParse(v!);
                  if (num == null || num <= 0) return 'Số tiền phải > 0';
                  return null;
                },
                onSaved: (v) => _amount = double.parse(v!),
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Mô tả', prefixIcon: Icon(Icons.description)),
                validator: (v) => v!.isEmpty ? 'Vui lòng nhập mô tả' : null,
                onSaved: (v) => _description = v!,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(labelText: 'Danh mục'),
                items: _categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                onChanged: (v) => setState(() => _category = v!),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<bool>(
                value: _isExpense,
                decoration: const InputDecoration(labelText: 'Loại giao dịch'),
                items: [
                  DropdownMenuItem(value: true, child: const Text('Chi tiêu')),
                  DropdownMenuItem(value: false, child: const Text('Thu nhập')),
                ],
                onChanged: (v) => setState(() => _isExpense = v!),
              ),
              const SizedBox(height: 16),
              ListTile(
                title: Text('Ngày: ${DateFormat('dd/MM/yyyy').format(_date)}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _date,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) setState(() => _date = picked);
                },
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    _formKey.currentState!.save();
                    final transaction = model.Transaction(
                      id: '',
                      amount: _amount,
                      description: _description,
                      date: _date,
                      category: _category,
                      isExpense: _isExpense,
                    );
                    Provider.of<TransactionProvider>(context, listen: false).addTransaction(transaction);
                    if (!mounted) return;
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã lưu giao dịch!')));
                  }
                },
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                child: const Text('Lưu'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}