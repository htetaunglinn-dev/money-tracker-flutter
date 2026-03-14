import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/network/api_client.dart';
import '../domain/user_model.dart';

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

const _kAccountsKey = 'mt_accounts';
const _kFakeToken = 'local_poc_token';

class AuthRepository {
  const AuthRepository(this._client, this._prefs);

  final ApiClient _client;
  final SharedPreferences _prefs;

  /// Local sign-in: validates email+password against SharedPreferences store.
  Future<({AppUser user, String token})> signInWithCredentials({
    required String email,
    required String password,
  }) async {
    final accounts = _loadAccounts();
    final match = accounts.cast<Map<String, dynamic>?>().firstWhere(
          (a) => a!['email'] == email && a['password'] == password,
          orElse: () => null,
        );
    if (match == null) throw const AuthException('Invalid email or password.');
    final user = AppUser(
      id: match['id'] as String,
      email: match['email'] as String,
      name: match['name'] as String,
    );
    await _client.saveToken(_kFakeToken);
    return (user: user, token: _kFakeToken);
  }

  /// Local registration: saves credentials to SharedPreferences.
  Future<void> register({
    required String username,
    required String email,
    required String password,
  }) async {
    final accounts = _loadAccounts();
    if (accounts.any((a) => a['email'] == email)) {
      throw const AuthException('Email already registered.');
    }
    accounts.add({
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'email': email,
      'name': username,
      'password': password,
    });
    await _prefs.setString(_kAccountsKey, jsonEncode(accounts));
  }

  /// Not supported in local POC mode.
  Future<({AppUser user, String token})> signInWithGoogle({
    required String idToken,
  }) async {
    throw const AuthException('Google sign-in is not available in POC mode.');
  }

  Future<void> signOut() => _client.clearToken();

  Future<bool> isAuthenticated() async {
    final token = await _client.readToken();
    return token != null;
  }

  List<Map<String, dynamic>> _loadAccounts() {
    final raw = _prefs.getString(_kAccountsKey);
    if (raw == null) return [];
    return (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  }
}
