// providers/auth_provider.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  AppUser? currentUser;
  bool isLoading = true;

  bool get isLoggedIn => currentUser != null;

  void init() {
    _auth.authStateChanges().listen((user) async {
      if (user == null) {
        currentUser = null;
        isLoading = false;
        notifyListeners();
        return;
      }
      final doc = await _db.collection('users').doc(user.uid).get();
      currentUser = AppUser.fromMap(doc.id, doc.data() ?? {});
      isLoading = false;
      notifyListeners();
    });
  }

  Future<void> login(String email, String password) async {
    isLoading = true;
    notifyListeners();
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final doc = await _db.collection('users').doc(cred.user!.uid).get();
      currentUser = AppUser.fromMap(doc.id, doc.data() ?? {});
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    isLoading = true;
    notifyListeners();
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final appUser = AppUser(
        id: cred.user!.uid,
        email: email,
        name: name,
        role: UserRole.user,
      );
      await _db.collection('users').doc(cred.user!.uid).set(appUser.toMap());
      currentUser = appUser;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    currentUser = null;
    notifyListeners();
  }
}
