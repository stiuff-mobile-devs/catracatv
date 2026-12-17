import 'dart:convert';

import 'package:catracatv/app/data/firebase/auth_user.dart';
import 'package:catracatv/app/data/firebase/firebase_provider.dart';
import 'package:catracatv/app/data/session/operator_group.dart';
import 'package:catracatv/app/data/session/operator_groups_provider.dart';
import 'package:catracatv/app/data/session/operator_session.dart';
import 'package:catracatv/app/data/session/session_storage_provider.dart';

class SessionRepository {
  SessionRepository(this._firebase, this._groups, this._storage);

  final FirebaseProvider _firebase;
  final OperatorGroupsProvider _groups;
  final SessionStorageProvider _storage;

  Future<AuthUser> signIn(String googleIdToken) =>
      _firebase.signIn(googleIdToken);

  Future<void> signOut() => _firebase.signOut();

  Future<AuthUser?> currentUser() => _firebase.currentUser();

  Future<String> getIdToken() => _firebase.getIdToken();

  Future<List<OperatorGroup>> fetchGroups(String email) async {
    final token = await _firebase.getIdToken();
    final groups = await _groups.fetchGroups(
      firebaseToken: token,
      email: email,
    );
    return groups.map(OperatorGroup.fromJson).toList();
  }

  Future<OperatorSession?> readSession() async {
    final saved = await _storage.read();
    if (saved == null) return null;
    return OperatorSession.fromJson(json.decode(saved) as Map<String, dynamic>);
  }

  Future<void> saveSession(OperatorSession session) =>
      _storage.write(json.encode(session.toJson()));

  Future<void> clearSession() => _storage.clear();
}
