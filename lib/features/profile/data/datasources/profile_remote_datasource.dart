import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/profile_model.dart';

abstract class ProfileRemoteDataSource {
  Future<ProfileModel> getProfile();
  Future<ProfileModel> updateProfile(ProfileModel profile);
  Future<String> uploadAvatar(String filePath);
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final FirebaseStorage _storage;

  ProfileRemoteDataSourceImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    FirebaseStorage? storage,
  })  : _firestore = firestore ?? FirebaseFirestore.instanceFor(app: Firebase.app(), databaseId: 'meddb'),
        _auth = auth ?? FirebaseAuth.instance,
        _storage = storage ?? FirebaseStorage.instance;

  String? get _uid => _auth.currentUser?.uid;

  @override
  Future<ProfileModel> getProfile() async {
    final uid = _uid;
    if (uid == null) throw ServerException('Not authenticated');
    final user = _auth.currentUser;

    try {
      final doc = await _firestore.collection('profiles').doc(uid).get();

      if (doc.exists && doc.data() != null) {
        final json = {
          ...doc.data()!,
          'id': uid,
          'email': (doc.data()!['email'] as String?) ?? (user?.email ?? ''),
        };
        return ProfileModel.fromJson(json);
      }
    } catch (_) {
      // Firestore unavailable — fall through to Auth defaults
    }

    // No Firestore profile yet — return defaults from Firebase Auth user
    return ProfileModel(
      id: uid,
      name: user?.displayName ?? '',
      email: user?.email ?? '',
      specialty: '',
      institution: '',
      phone: user?.phoneNumber,
      createdAt: DateTime.now(),
      token: '',
    );
  }

  @override
  Future<ProfileModel> updateProfile(ProfileModel profile) async {
    try {
      final uid = _uid;
      if (uid == null) throw ServerException('Not authenticated');

      final user = _auth.currentUser;
      if (user != null) {
        final nextName = profile.name.trim();
        final currentName = (user.displayName ?? '').trim();
        if (nextName.isNotEmpty && nextName != currentName) {
          await user.updateDisplayName(nextName);
        }

        final nextEmail = profile.email.trim();
        final currentEmail = (user.email ?? '').trim();
        if (nextEmail.isNotEmpty && nextEmail != currentEmail) {
          await user.updateEmail(nextEmail);
          await user.reload();
        }
      }

      final data = profile.toJson()..remove('id')..remove('token');
      await _firestore.collection('profiles').doc(uid).set(data, SetOptions(merge: true));
      return profile;
    } on FirebaseException catch (e) {
      if (e.code == 'requires-recent-login') {
        throw ServerException('For security, please log in again before changing your email.');
      }
      throw ServerException(e.message ?? 'Failed to update profile');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<String> uploadAvatar(String filePath) async {
    try {
      final uid = _uid;
      if (uid == null) throw ServerException('Not authenticated');

      final file = File(filePath);
      if (!file.existsSync()) {
        throw ServerException('Selected image file was not found');
      }

      final extension = file.path.split('.').last.toLowerCase();
      final ref = _storage.ref().child('users/$uid/avatar_${DateTime.now().millisecondsSinceEpoch}.$extension');
      final metadata = SettableMetadata(contentType: 'image/$extension');
      await ref.putFile(file, metadata);
      return await ref.getDownloadURL();
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Failed to upload avatar');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }
}
