import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/products/data/datasources/product_image_storage.dart';
import 'package:matjary_admin/features/products/data/repositories/products_repository_impl.dart';

void main() {
  group('ProductImageStorage.upload', () {
    test('sends raw bytes, no multipart, no x-upsert header', () async {
      late http.Request captured;
      final storage = ProductImageStorage(
        baseUrl: 'https://example.supabase.co/',
        publishableKey: 'publishable-key',
        accessToken: () => 'admin-access-token',
        httpClient: MockClient((request) async {
          captured = request;
          return http.Response('{"Key":"product-images/x"}', 200);
        }),
      );
      final bytes = Uint8List.fromList([1, 2, 3, 4]);

      await storage.upload(
        path: 'products/phone-x/abc.webp',
        bytes: bytes,
        contentType: 'image/webp',
      );

      expect(captured.method, 'POST');
      expect(
        captured.url.toString(),
        'https://example.supabase.co/storage/v1/object/product-images/'
        'products/phone-x/abc.webp',
      );
      // Raw binary body, exactly the picked bytes.
      expect(captured.bodyBytes, bytes);
      expect(captured.headers['Content-Type'], 'image/webp');
      expect(captured.headers['apikey'], 'publishable-key');
      expect(captured.headers['Authorization'], 'Bearer admin-access-token');
      // The SDK shape that failed live: multipart + x-upsert.
      expect(
        captured.headers.keys.map((key) => key.toLowerCase()),
        isNot(contains('x-upsert')),
      );
      expect(captured.headers['Content-Type'], isNot(contains('multipart')));
    });

    test('content type follows the picked image type', () async {
      final seen = <String?>[];
      final storage = ProductImageStorage(
        baseUrl: 'https://example.supabase.co',
        publishableKey: 'k',
        accessToken: () => 't',
        httpClient: MockClient((request) async {
          seen.add(request.headers['Content-Type']);
          return http.Response('{}', 200);
        }),
      );
      for (final type in ['image/jpeg', 'image/png', 'image/webp']) {
        await storage.upload(
          path: 'products/a/b',
          bytes: Uint8List(1),
          contentType: type,
        );
      }
      expect(seen, ['image/jpeg', 'image/png', 'image/webp']);
    });

    test('server rejection surfaces status and message', () async {
      final storage = ProductImageStorage(
        baseUrl: 'https://example.supabase.co',
        publishableKey: 'k',
        accessToken: () => 't',
        httpClient: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'statusCode': '403',
              'error': 'Unauthorized',
              'message': 'new row violates row-level security policy',
            }),
            400,
          ),
        ),
      );

      await expectLater(
        storage.upload(
          path: 'products/a/b.webp',
          bytes: Uint8List(1),
          contentType: 'image/webp',
        ),
        throwsA(
          isA<ProductImageStorageException>().having(
            (error) => error.detail,
            'detail',
            '403: Unauthorized: new row violates row-level security policy',
          ),
        ),
      );
    });
  });

  group('ProductImageStorage.remove', () {
    test('DELETE with JSON prefixes, returns confirmed names', () async {
      late http.Request captured;
      final storage = ProductImageStorage(
        baseUrl: 'https://example.supabase.co',
        publishableKey: 'publishable-key',
        accessToken: () => 'admin-access-token',
        httpClient: MockClient((request) async {
          captured = request;
          return http.Response(
            jsonEncode([
              {'name': 'abc.webp'},
            ]),
            200,
          );
        }),
      );

      final removed = await storage.remove([
        'products/phone-x/abc.webp',
        'products/phone-x/missing.webp',
      ]);

      expect(captured.method, 'DELETE');
      expect(
        captured.url.toString(),
        'https://example.supabase.co/storage/v1/object/product-images',
      );
      expect(jsonDecode(captured.body), {
        'prefixes': [
          'products/phone-x/abc.webp',
          'products/phone-x/missing.webp',
        ],
      });
      expect(captured.headers['Authorization'], 'Bearer admin-access-token');
      expect(removed, ['abc.webp']);
    });

    test('empty paths never hit the network', () async {
      var called = false;
      final storage = ProductImageStorage(
        baseUrl: 'https://example.supabase.co',
        publishableKey: 'k',
        accessToken: () => 't',
        httpClient: MockClient((_) async {
          called = true;
          return http.Response('[]', 200);
        }),
      );
      expect(await storage.remove(const []), isEmpty);
      expect(called, isFalse);
    });
  });

  test('storage exception maps to a failure carrying the detail', () {
    final failure = mapProductsFailure(
      const ProductImageStorageException(detail: '403: Unauthorized: nope'),
    );
    expect(failure, isA<ImageStorageFailure>());
    expect((failure as ImageStorageFailure).detail, '403: Unauthorized: nope');
  });
}
