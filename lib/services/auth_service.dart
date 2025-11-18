import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<String?> get userId => _auth.authStateChanges().map((user) => user?.uid);

  Future<String?> signIn(String email, String password) async {
    final user = await _auth.signInWithEmailAndPassword(email: email, password: password);
    return user.user?.uid;
  }

  Future<String?> signUp(String email, String password) async {
    final user = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    return user.user?.uid;
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}