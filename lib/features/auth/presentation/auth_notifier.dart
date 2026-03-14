import 'dart:convert';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../shared/providers/shared_providers.dart';
import '../data/auth_repository.dart';
import '../domain/user_model.dart';

part 'auth_notifier.g.dart';

const _kUserKey = 'mt_user';

@riverpod
class AuthNotifier extends _$AuthNotifier {
  @override
  Future<AppUser?> build() async {
    final isAuth = await ref.read(authRepositoryProvider).isAuthenticated();
    if (!isAuth) return null;
    final prefs = ref.read(sharedPreferencesProvider);
    final raw = prefs.getString(_kUserKey);
    if (raw == null) return null;
    _cachedUser = AppUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    return _cachedUser;
  }

  AppUser? _cachedUser;

  void _persistUser(AppUser user) {
    ref.read(sharedPreferencesProvider).setString(_kUserKey, jsonEncode(user.toJson()));
  }

  Future<void> signInWithCredentials({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final result = await ref
          .read(authRepositoryProvider)
          .signInWithCredentials(email: email, password: password);
      _cachedUser = result.user;
      _persistUser(result.user);
      return result.user;
    });
  }

  Future<void> signInWithGoogle() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) throw AuthException('Google sign-in cancelled.');

      final auth = await googleUser.authentication;
      final idToken = auth.idToken;
      if (idToken == null) throw AuthException('No Google ID token received.');

      final result = await ref
          .read(authRepositoryProvider)
          .signInWithGoogle(idToken: idToken);
      _cachedUser = result.user;
      _persistUser(result.user);
      return result.user;
    });
  }

  Future<void> register({
    required String username,
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref
          .read(authRepositoryProvider)
          .register(username: username, email: email, password: password);
      // After registration, sign in automatically.
      final result = await ref
          .read(authRepositoryProvider)
          .signInWithCredentials(email: email, password: password);
      _cachedUser = result.user;
      _persistUser(result.user);
      return result.user;
    });
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    ref.read(sharedPreferencesProvider).remove(_kUserKey);
    _cachedUser = null;
    state = const AsyncData(null);
  }
}
