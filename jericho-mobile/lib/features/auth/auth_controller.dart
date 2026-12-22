import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/storage/user_store_provider.dart';

class AuthUser {
  const AuthUser({required this.id, required this.email, required this.firstName});

  factory AuthUser.fromJson(Map<String, dynamic> j) =>
      AuthUser(id: j['id'] as int, email: j['email'] as String, firstName: (j['first_name'] as String?) ?? '');

  final int id;
  final String email;
  final String firstName;

  Map<String, dynamic> toJson() => {'id': id, 'email': email, 'first_name': firstName};
}

/// Erreur d'authentification avec un message à afficher, ou null si le
/// problème vient du réseau (le texte générique est alors choisi par l'écran).
class AuthException implements Exception {
  const AuthException(this.message, {this.isNetwork = false});

  final String? message;
  final bool isNetwork;
}

final tokenStoreProvider = Provider<TokenStore>((ref) => TokenStore());

final apiClientProvider = Provider<Dio>((ref) => buildApiClient(
      ref.watch(tokenStoreProvider),
      onSessionExpired: () => ref.read(authControllerProvider.notifier).signedOut(),
    ));

/// Utilisateur connecté (null = pas de compte ou déconnecté).
/// Le profil est mis en cache localement pour démarrer sans réseau.
final authControllerProvider = NotifierProvider<AuthController, AuthUser?>(AuthController.new);

class AuthController extends Notifier<AuthUser?> {
  static const _key = 'auth.user';

  @override
  AuthUser? build() {
    final raw = ref.read(userStoreProvider).getSetting(_key);
    if (raw == null) return null;
    try {
      return AuthUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      return null;
    }
  }

  Dio get _api => ref.read(apiClientProvider);

  Future<void> login({required String email, required String password}) async {
    try {
      final res = await _api.post<Map<String, dynamic>>(
        '/users/login/',
        data: {'email': email.trim(), 'password': password},
        options: Options(extra: {'auth': false}),
      );
      final data = res.data!;
      await ref.read(tokenStoreProvider).save(access: data['access'] as String, refresh: data['refresh'] as String?);
      _setUser(AuthUser.fromJson(data['user'] as Map<String, dynamic>));
    } on DioException catch (e) {
      throw _toAuthException(e);
    }
  }

  Future<void> register({required String firstName, required String email, required String password}) async {
    try {
      await _api.post<Map<String, dynamic>>(
        '/users/register/',
        data: {'first_name': firstName.trim(), 'email': email.trim(), 'password': password},
        options: Options(extra: {'auth': false}),
      );
    } on DioException catch (e) {
      throw _toAuthException(e);
    }
    await login(email: email, password: password);
  }

  Future<void> logout() async {
    await ref.read(tokenStoreProvider).clear();
    signedOut();
  }

  /// Appelé aussi quand la session a expiré côté serveur.
  void signedOut() {
    ref.read(userStoreProvider).setSetting(_key, null);
    state = null;
  }

  void _setUser(AuthUser user) {
    ref.read(userStoreProvider).setSetting(_key, jsonEncode(user.toJson()));
    state = user;
  }

  AuthException _toAuthException(DioException e) {
    final noResponse = e.response == null;
    return AuthException(apiErrorMessage(e), isNetwork: noResponse);
  }
}
