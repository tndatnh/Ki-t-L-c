import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:quan_ly_chi_tieu_firebase/models/transaction.dart' as model;

class TransactionService {
  FirebaseFirestore db = FirebaseFirestore.instance;

  Stream<List<model.Transaction>> getTransactions(String uid) {
    return db
        .collection('users')
        .doc(uid)
        .collection('transactions')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => model.Transaction.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    });
  }

  Future<void> addTransaction(String uid, model.Transaction transaction) async {
    await db
        .collection('users')
        .doc(uid)
        .collection('transactions')
        .add(transaction.toMap());
  }

  Future<void> deleteTransaction(String uid, String id) async {
    await db.collection('users').doc(uid).collection('transactions').doc(id).delete();
  }
}