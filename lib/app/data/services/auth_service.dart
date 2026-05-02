import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';

class AuthService extends GetxService {
  AuthService({FirebaseAuth? firebaseAuth})
      : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _bindAuthStream = true;

  AuthService.testing()
      : _firebaseAuth = null,
        _bindAuthStream = false;

  final FirebaseAuth? _firebaseAuth;
  final bool _bindAuthStream;
  final Rxn<User> firebaseUser = Rxn<User>();

  User? get currentUser => firebaseUser.value;
  bool get isLoggedIn => currentUser != null;

  @override
  void onReady() {
    super.onReady();
    if (!_bindAuthStream) {
      return;
    }

    firebaseUser.bindStream(_auth.authStateChanges());
    ever<User?>(firebaseUser, _handleAuthChanged);
  }

  Future<UserCredential> login({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential> register({
    required String email,
    required String password,
  }) {
    return _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> logout() {
    return _auth.signOut();
  }

  FirebaseAuth get _auth {
    final firebaseAuth = _firebaseAuth;

    if (firebaseAuth == null) {
      throw StateError('Firebase Auth is not available in this environment.');
    }

    return firebaseAuth;
  }

  void _handleAuthChanged(User? user) {
    final targetRoute = user == null ? AppRoutes.login : AppRoutes.home;

    if (Get.currentRoute != targetRoute) {
      Get.offAllNamed(targetRoute);
    }
  }
}
