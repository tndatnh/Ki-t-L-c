import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:quan_ly_chi_tieu_firebase/models/transaction.dart';
import 'package:quan_ly_chi_tieu_firebase/providers/transaction_provider.dart';
import 'package:quan_ly_chi_tieu_firebase/screens/add_transaction_screen.dart';
import 'package:quan_ly_chi_tieu_firebase/services/auth_service.dart'; // ← THÊM DÒNG NÀY

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TransactionProvider>(context);
    final transactions = provider.transactions;
    final balance = provider.totalIncome - provider.totalExpense;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý Chi tiêu'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => AuthService().signOut(),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text('Số dư', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text(
                        NumberFormat.currency(locale: 'vi_VN', symbol: '₫').format(balance),
                        style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                          color: balance >= 0 ? Colors.green : Colors.red,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStat(context, 'Thu nhập', provider.totalIncome, Colors.green),
                          _buildStat(context, 'Chi tiêu', provider.totalExpense, Colors.red),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (provider.expenseByCategory.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Chi tiêu theo danh mục', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 200,
                          child: PieChart(
                            PieChartData(
                              sections: List.generate(
                                provider.expenseByCategory.entries.length,
                                    (i) {
                                  final entry = provider.expenseByCategory.entries.toList()[i];
                                  return PieChartSectionData(
                                    value: entry.value,
                                    title: entry.key,
                                    color: [Colors.blue, Colors.green, Colors.orange, Colors.purple, Colors.red][i % 5],
                                    radius: 50,
                                    titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                                  );
                                },
                              ),
                              centerSpaceRadius: 40,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          SliverList.builder(
            itemCount: transactions.isEmpty ? 1 : transactions.length,
            itemBuilder: (context, index) {
              if (transactions.isEmpty) {
                return const Center(child: Text('Chưa có giao dịch nào.'));
              }
              return _buildTransactionItem(context, transactions[index]);
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildStat(BuildContext context, String label, double value, Color color) {
    return Column(
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        Text(
          NumberFormat.currency(locale: 'vi_VN', symbol: '₫').format(value),
          style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildTransactionItem(BuildContext context, Transaction t) {
    final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        title: Text(t.description),
        subtitle: Text(DateFormat('dd/MM/yyyy HH:mm').format(t.date)),
        trailing: Text(
          formatter.format(t.amount),
          style: TextStyle(color: t.isExpense ? Colors.red : Colors.green, fontWeight: FontWeight.bold),
        ),
        leading: CircleAvatar(
          backgroundColor: t.isExpense ? Colors.red.shade100 : Colors.green.shade100,
          child: Icon(t.isExpense ? Icons.remove : Icons.add, color: t.isExpense ? Colors.red : Colors.green),
        ),
        onTap: () {},
        onLongPress: () {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Xác nhận'),
              content: const Text('Xóa giao dịch này?'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
                TextButton(
                  onPressed: () {
                    context.read<TransactionProvider>().deleteTransaction(t.id);
                    Navigator.pop(ctx);
                  },
                  child: const Text('Xóa', style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}