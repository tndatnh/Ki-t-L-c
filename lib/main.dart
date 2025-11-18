import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quan_ly_chi_tieu_firebase/providers/transaction_provider.dart';
import 'package:quan_ly_chi_tieu_firebase/screens/auth_screen.dart';
import 'package:quan_ly_chi_tieu_firebase/screens/home_screen.dart';
import 'package:quan_ly_chi_tieu_firebase/services/auth_service.dart'; // ✅ BẮT BUỘC

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TransactionProvider()),
      ],
      child: MaterialApp(
        title: 'Quản lý Chi tiêu',
        theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService(); // ✅ ĐÃ KHAI BÁO
    return StreamBuilder<String?>(
      stream: authService.userId,
      builder: (context, snapshot) {
        final uid = snapshot.data;
        context.read<TransactionProvider>().setUserId(uid);
        return uid == null ? const AuthScreen() : const HomeScreen();
      },
    );
  }
}