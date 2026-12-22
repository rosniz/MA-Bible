import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// URL de l'API, modifiable au build : `--dart-define=API_URL=https://…/api/v1`.
const apiBaseUrl = String.fromEnvironment('API_URL', defaultValue: 'https://bible-api.visiontech.vision/api/v1');

/// Jetons JWT, conservés dans le stockage chiffré d'Android (Keystore).
class TokenStore {
  TokenStore([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static const _access = 'auth.access';
  static const _refresh = 'auth.refresh';

  Future<String?> get access => _storage.read(key: _access);
  Future<String?> get refresh => _storage.read(key: _refresh);

  Future<void> save({required String access, String? refresh}) async {
    await _storage.write(key: _access, value: access);
    if (refresh != null) await _storage.write(key: _refresh, value: refresh);
  }

  Future<void> clear() async {
    await _storage.delete(key: _access);
    await _storage.delete(key: _refresh);
  }
}

/// Client HTTP : ajoute le jeton et le renouvelle une fois si l'API répond 401.
Dio buildApiClient(TokenStore tokens, {void Function()? onSessionExpired}) {
  final dio = Dio(BaseOptions(
    baseUrl: apiBaseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 60), // les réponses IA peuvent être longues
    contentType: Headers.jsonContentType,
  ));

  dio.interceptors.add(QueuedInterceptorsWrapper(
    onRequest: (options, handler) async {
      final token = await tokens.access;
      if (token != null && options.extra['auth'] != false) {
        options.headers['Authorization'] = 'Bearer $token';
      }
      handler.next(options);
    },
    onError: (error, handler) async {
      final request = error.requestOptions;
      final refresh = await tokens.refresh;
      final canRetry = error.response?.statusCode == 401 && refresh != null && request.extra['retried'] != true;
      if (!canRetry) return handler.next(error);

      try {
        final res = await Dio(BaseOptions(baseUrl: apiBaseUrl)).post<Map<String, dynamic>>(
          '/users/token/refresh/',
          data: {'refresh': refresh},
        );
        await tokens.save(access: res.data!['access'] as String, refresh: res.data!['refresh'] as String?);
        request.extra['retried'] = true;
        handler.resolve(await dio.fetch(request));
      } on DioException {
        await tokens.clear();
        onSessionExpired?.call();
        handler.next(error);
      }
    },
  ));
  return dio;
}

/// Message lisible à partir d'une erreur de l'API (DRF renvoie
/// `{"detail": "…"}` ou `{"champ": ["…"]}`).
String? apiErrorMessage(Object error) {
  if (error is! DioException) return null;
  final data = error.response?.data;
  if (data is Map) {
    if (data['detail'] is String) return data['detail'] as String;
    for (final value in data.values) {
      if (value is List && value.isNotEmpty && value.first is String) return value.first as String;
      if (value is String) return value;
    }
  }
  return null;
}
