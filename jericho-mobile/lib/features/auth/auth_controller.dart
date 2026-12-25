import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/api/api_client.dart';
import '../../core/config.dart';
import '../../core/storage/user_store_provider.dart';

class AuthUser {
  const AuthUser({required this.id, required this.email, required this.firstName, this.hasPassword = true});

  factory AuthUser.fromJson(Map<String, dynamic> j) => AuthUser(
    id: j['id'] as int,
    email: j['email'] as String,
    firstName: (j['first_name'] as String?) ?? '',
    hasPassword: j['has_password'] as bool? ?? true,
  );

  final int id;
  final String email;
  final String firstName;

  /// Faux pour un compte créé avec Google : pas de mot de passe tant qu'il n'en choisit pas.
  final bool hasPassword;

  AuthUser copyWith({String? firstName, bool? hasPassword}) => AuthUser(
    id: id,
    email: email,
    firstName: firstName ?? this.firstName,
    hasPassword: hasPassword ?? this.hasPassword,
  );

  Map<String, dynamic> toJson() => {'id': id, 'email': email, 'first_name': firstName, 'has_password': hasPassword};
}

/// La connexion Google n'est pas encore configurée dans cette version de l'app.
class GoogleSignInUnavailable implements Exception {
  const GoogleSignInUnavailable();
}

/// Erreur d'authentification avec un message à afficher, ou null si le
/// problème vient du réseau (le texte générique est alors choisi par l'écran).
class AuthException implements Exception {
  const AuthException(this.message, {this.isNetwork = false});

  final String? message;
  final bool isNetwork;
}

final tokenStoreProvider = Provider<TokenStore>((ref) => TokenStore());

final apiClientProvider = Provider<Dio>(
  (ref) => buildApiClient(
    ref.watch(tokenStoreProvider),
    onSessionExpired: () => ref.read(authControllerProvider.notifier).signedOut(),
  ),
);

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

  static bool _googleReady = false;

  /// « Continuer avec Google ». Renvoie faux si la personne a fermé le choix du compte.
  Future<bool> signInWithGoogle() async {
    if (googleWebClientId.isEmpty) throw const GoogleSignInUnavailable();
    final google = GoogleSignIn.instance;
    String? idToken;
    try {
      if (!_googleReady) {
        await google.initialize(serverClientId: googleWebClientId);
        _googleReady = true;
      }
      final account = await google.authenticate(scopeHint: const ['email']);
      idToken = account.authentication.idToken;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled || e.code == GoogleSignInExceptionCode.interrupted) {
        return false;
      }
      throw AuthException(e.description);
    }
    if (idToken == null) throw const AuthException(null);
    try {
      final res = await _api.post<Map<String, dynamic>>(
        '/users/google/',
        data: {'id_token': idToken},
        options: Options(extra: {'auth': false}),
      );
      final data = res.data!;
      await ref.read(tokenStoreProvider).save(access: data['access'] as String, refresh: data['refresh'] as String?);
      _setUser(AuthUser.fromJson(data['user'] as Map<String, dynamic>));
      return true;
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

  /// Envoie un code à 6 chiffres par e-mail (même réponse que le compte existe ou non).
  Future<void> requestPasswordReset(String email, {required String language}) async {
    try {
      await _api.post<Map<String, dynamic>>(
        '/users/password-reset/',
        data: {'email': email.trim(), 'language': language},
        options: Options(extra: {'auth': false}),
      );
    } on DioException catch (e) {
      throw _toAuthException(e);
    }
  }

  /// Enregistre le nouveau mot de passe avec le code reçu, puis connecte.
  Future<void> confirmPasswordReset({required String email, required String code, required String password}) async {
    try {
      await _api.post<Map<String, dynamic>>(
        '/users/password-reset/confirm/',
        data: {'email': email.trim(), 'code': code.trim(), 'new_password': password},
        options: Options(extra: {'auth': false}),
      );
    } on DioException catch (e) {
      throw _toAuthException(e);
    }
    await login(email: email, password: password);
  }

  Future<void> updateFirstName(String firstName) async {
    try {
      final res = await _api.patch<Map<String, dynamic>>('/users/profile/', data: {'first_name': firstName.trim()});
      _setUser(AuthUser.fromJson(res.data!));
    } on DioException catch (e) {
      throw _toAuthException(e);
    }
  }

  Future<void> changePassword({required String current, required String next}) async {
    try {
      await _api.post<Map<String, dynamic>>(
        '/users/change-password/',
        data: {'old_password': current, 'new_password': next},
      );
    } on DioException catch (e) {
      throw _toAuthException(e);
    }
    final user = state;
    if (user != null && !user.hasPassword) _setUser(user.copyWith(hasPassword: true));
  }

  /// Supprime le compte sur le serveur, puis déconnecte le téléphone. La confirmation est
  /// le mot de passe, ou l'adresse e-mail retapée pour un compte créé avec Google.
  Future<void> deleteAccount(String confirmation) async {
    final withPassword = state?.hasPassword ?? true;
    try {
      await _api.post<void>(
        '/users/delete-account/',
        data: withPassword ? {'password': confirmation} : {'email': confirmation},
      );
    } on DioException catch (e) {
      throw _toAuthException(e);
    }
    await logout();
  }

  Future<void> logout() async {
    await ref.read(tokenStoreProvider).clear();
    // Au prochain « Continuer avec Google », le choix du compte est proposé à nouveau.
    if (_googleReady) await GoogleSignIn.instance.signOut().catchError((_) {});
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
