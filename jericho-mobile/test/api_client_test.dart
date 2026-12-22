import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jericho/core/api/api_client.dart';

DioException _err(Object? data, {int status = 400}) {
  final req = RequestOptions(path: '/x');
  return DioException(requestOptions: req, response: Response(requestOptions: req, statusCode: status, data: data));
}

void main() {
  test('lit le message "detail" de DRF', () {
    expect(apiErrorMessage(_err({'detail': 'Identifiants invalides.'}, status: 401)), 'Identifiants invalides.');
  });

  test('lit la première erreur de champ', () {
    expect(
      apiErrorMessage(_err({'email': ['Un objet utilisateur avec ce champ email existe déjà.']})),
      'Un objet utilisateur avec ce champ email existe déjà.',
    );
  });

  test('renvoie null sans réponse exploitable', () {
    expect(apiErrorMessage(_err(null)), isNull);
    expect(apiErrorMessage(Exception('x')), isNull);
  });
}
