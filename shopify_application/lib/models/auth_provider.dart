import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  User? _user;
  User? get user => _user;

  // User profile data from Firestore
  Map<String, dynamic> _profileData = {};
  Map<String, dynamic> get profileData => _profileData;

  String get displayName =>
      _profileData['name'] ??
      _user?.displayName ??
      (_user?.email?.split('@').first ?? 'User');

  String get email => _user?.email ?? 'Not logged in';

  String? get profileImageUrl => _profileData['profileImage'];

  String get phone => _profileData['phone'] ?? '';

  String get gender => _profileData['gender'] ?? '';

  String get birthday => _profileData['birthday'] ?? '';

  AuthProvider() {
    _auth.authStateChanges().listen((user) {
      _user = user;
      if (user != null) {
        _loadProfileData();
      } else {
        _profileData = {};
      }
      notifyListeners();
    });
  }

  // Load user profile data from Firestore
  Future<void> _loadProfileData() async {
    if (_user == null) return;
    try {
      final doc = await _firestore.collection('users').doc(_user!.uid).get();
      if (doc.exists) {
        _profileData = doc.data() ?? {};
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading profile: $e');
    }
  }

  // Register
  Future<String?> register(String email, String password) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      // Create user document in Firestore
      await _firestore.collection('users').doc(cred.user!.uid).set({
        'name': email.split('@').first,
        'email': email,
        'profileImage': '',
        'phone': '',
        'gender': '',
        'birthday': '',
        'createdAt': FieldValue.serverTimestamp(),
      });
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  // Login
  Future<String?> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
          email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  // Update display name
  Future<String?> updateDisplayName(String newName) async {
    try {
      await _user!.updateDisplayName(newName);
      await _firestore.collection('users').doc(_user!.uid).update({
        'name': newName,
      });
      _profileData['name'] = newName;
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // Update phone number
  Future<String?> updatePhone(String newPhone) async {
    try {
      await _firestore.collection('users').doc(_user!.uid).update({
        'phone': newPhone,
      });
      _profileData['phone'] = newPhone;
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // Update gender
  Future<String?> updateGender(String newGender) async {
    try {
      await _firestore.collection('users').doc(_user!.uid).update({
        'gender': newGender,
      });
      _profileData['gender'] = newGender;
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // Update birthday
  Future<String?> updateBirthday(String newBirthday) async {
    try {
      await _firestore.collection('users').doc(_user!.uid).update({
        'birthday': newBirthday,
      });
      _profileData['birthday'] = newBirthday;
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // Upload profile photo
  Future<String?> uploadProfilePhoto(File imageFile) async {
    try {
      final ref = _storage
          .ref()
          .child('profile_images/${_user!.uid}.jpg');

      await ref.putFile(imageFile);
      final downloadUrl = await ref.getDownloadURL();

      await _user!.updatePhotoURL(downloadUrl);
      await _firestore.collection('users').doc(_user!.uid).update({
        'profileImage': downloadUrl,
      });

      _profileData['profileImage'] = downloadUrl;
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // Change password
  Future<String?> changePassword(
      String currentPassword, String newPassword) async {
    try {
      final cred = EmailAuthProvider.credential(
        email: _user!.email!,
        password: currentPassword,
      );
      await _user!.reauthenticateWithCredential(cred);
      await _user!.updatePassword(newPassword);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
  }
}
