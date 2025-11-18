import 'package:flutter/foundation.dart';
import 'package:quan_ly_chi_tieu_firebase/models/transaction.dart' as model;
import 'package:quan_ly_chi_tieu_firebase/services/transaction_service.dart';

class TransactionProvider with ChangeNotifier {
  final TransactionService _service = TransactionService();
  List<model.Transaction> _transactions = [];
  String? _userId;

  List<model.Transaction> get transactions => _transactions;
  bool get isLoading => _userId == null;

  void setUserId(String? uid) {
    _userId = uid;
    if (uid != null) {
      _listenToTransactions(uid);
    } else {
      _transactions = [];
      notifyListeners();
    }
  }

  void _listenToTransactions(String uid) {
    _service.getTransactions(uid).listen((transactions) {
      _transactions = transactions;
      notifyListeners();
    });
  }

  Future<void> addTransaction(model.Transaction transaction) async {
    if (_userId == null) return;
    await _service.addTransaction(_userId!, transaction);
    notifyListeners();
  }

  Future<void> deleteTransaction(String id) async {
    if (_userId == null) return;
    await _service.deleteTransaction(_userId!, id);
    notifyListeners();
  }

  Map<String, double> get expenseByCategory {
    final Map<String, double> map = {};
    _transactions
        .where((t) => t.isExpense)
        .forEach((t) {
      map[t.category] = (map[t.category] ?? 0) + t.amount;
    });
    return map;
  }

  double get totalIncome =>
      _transactions.where((t) => !t.isExpense).map((t) => t.amount).fold(0.0, (a, b) => a + b);

  double get totalExpense =>
      _transactions.where((t) => t.isExpense).map((t) => t.amount).fold(0.0, (a, b) => a + b);
}