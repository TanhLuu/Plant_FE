import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plant_care_flutter/core/constants/api_constants.dart';
import 'package:plant_care_flutter/core/constants/app_constants.dart';
import 'package:plant_care_flutter/core/network/auth_interceptor.dart';

class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.reply);

  final (int, Object) Function(RequestOptions request) reply;
  final List<String> paths = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    paths.add(options.path);
    final (status, body) = reply(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const storage = FlutterSecureStorage();

  (Dio, FakeAdapter) createDio(
    (int, Object) Function(RequestOptions request) reply,
  ) {
    final adapter = FakeAdapter(reply);
    final dio = Dio(BaseOptions(baseUrl: 'http://gateway.test'))
      ..httpClientAdapter = adapter;
    dio.interceptors.add(AuthInterceptor(dio: dio, secureStorage: storage));
    return (dio, adapter);
  }

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      AppConstants.accessTokenKey: 'old',
      AppConstants.refreshTokenKey: 'refresh-1',
    });
  });

  test('refreshes once when several requests fail together', () async {
    final (dio, adapter) = createDio((request) {
      if (request.path == ApiConstants.authRefresh) {
        return (
          200,
          {
            'data': {'accessToken': 'new', 'refreshToken': 'refresh-2'},
          },
        );
      }
      return request.headers['Authorization'] == 'Bearer new'
          ? (200, {'path': request.path})
          : (401, {});
    });

    final responses = await Future.wait([dio.get('/a'), dio.get('/b')]);

    expect(responses.map((r) => r.data['path']), ['/a', '/b']);
    expect(
      adapter.paths.where((path) => path == ApiConstants.authRefresh),
      hasLength(1),
    );
    expect(
      await storage.read(key: AppConstants.refreshTokenKey),
      'refresh-2',
    );
  });

  test('ends the session when the refresh is refused', () async {
    final (dio, _) = createDio((_) => (401, {}));

    await expectLater(dio.get('/a'), throwsA(isA<DioException>()));

    expect(await storage.read(key: AppConstants.accessTokenKey), isNull);
    expect(await storage.read(key: AppConstants.refreshTokenKey), isNull);
  });

  test('gives up when the repeated request is refused too', () async {
    final (dio, adapter) = createDio((request) {
      return request.path == ApiConstants.authRefresh
          ? (
              200,
              {
                'data': {'accessToken': 'new', 'refreshToken': 'refresh-2'},
              },
            )
          : (401, {});
    });

    await expectLater(dio.get('/a'), throwsA(isA<DioException>()));

    expect(adapter.paths, ['/a', ApiConstants.authRefresh, '/a']);
  });
}
