import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// Raw Storage HTTP calls for product images, deliberately NOT the
/// supabase storage SDK upload.
///
/// `storage_client`'s `uploadBinary` always sends the file as
/// multipart/form-data (with a `cacheControl` field) plus an
/// `x-upsert: false` header. On this project that request shape is
/// rejected by the storage API even for the admin, while the RLS
/// policies themselves are correct (proven by role-simulated SQL
/// checks): the product saved, no storage object ever appeared,
/// and retrying from the edit page failed the same way. The
/// storage API also accepts a plain binary POST body, which is
/// what the official JS client sends for `File`/`Blob` uploads, so
/// this gateway sends exactly that: raw bytes, the image
/// content type, no multipart wrapper, no `x-upsert` header
/// (paths are unique, so upsert is never wanted).
///
/// Remove uses the same raw style for consistency: a DELETE with
/// a JSON `prefixes` body, mirroring the SDK's wire format.
///
/// Auth: the publishable key as `apikey` plus the signed-in
/// admin's access token as the bearer token, read fresh on every
/// call so a refreshed session is picked up. RLS (`is_admin()`,
/// `products/` prefix) still gates every request server-side.
class ProductImageStorage {
  ProductImageStorage({
    required this.baseUrl,
    required this.publishableKey,
    required this.accessToken,
    http.Client? httpClient,
    this.bucket = 'product-images',
  }) : _httpClient = httpClient ?? http.Client();

  /// Project URL, e.g. `https://<ref>.supabase.co` (no trailing
  /// slash needed; one is tolerated).
  final String baseUrl;
  final String publishableKey;

  /// Current session access token, or null when signed out.
  final String? Function() accessToken;
  final String bucket;
  final http.Client _httpClient;

  String get _root =>
      '${baseUrl.replaceAll(RegExp(r'/+$'), '')}/storage/v1/object';

  Map<String, String> _headers({String? contentType}) {
    final token = accessToken();
    return {
      'apikey': publishableKey,
      'Authorization': 'Bearer ${token ?? publishableKey}',
      'Content-Type': ?contentType,
    };
  }

  /// Uploads [bytes] to [path] inside the bucket as a raw binary
  /// POST. Throws [ProductImageStorageException] with the server
  /// detail on any non-2xx response.
  Future<void> upload({
    required String path,
    required Uint8List bytes,
    required String contentType,
  }) async {
    final encodedPath = path.split('/').map(Uri.encodeComponent).join('/');
    final response = await _httpClient.post(
      Uri.parse('$_root/$bucket/$encodedPath'),
      headers: _headers(contentType: contentType),
      body: bytes,
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ProductImageStorageException.fromResponse(response);
    }
  }

  /// Removes [paths] and returns the object names the server
  /// confirms removed (last path segment of each), matching the
  /// shape the SDK returned so orphan detection stays the same.
  Future<List<String>> remove(List<String> paths) async {
    if (paths.isEmpty) return const [];
    final response = await _httpClient.delete(
      Uri.parse('$_root/$bucket'),
      headers: _headers(contentType: 'application/json'),
      body: jsonEncode({'prefixes': paths}),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ProductImageStorageException.fromResponse(response);
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! List) return const [];
    return [
      for (final item in decoded)
        if (item is Map && item['name'] is String) item['name'] as String,
    ];
  }
}

/// A storage API rejection, carrying the server's own status and
/// message so the UI can show them (a screenshot then diagnoses
/// the failure without a repro). Never carries tokens: the
/// detail is built only from the response body.
class ProductImageStorageException implements Exception {
  const ProductImageStorageException({required this.detail});

  factory ProductImageStorageException.fromResponse(http.Response response) {
    var detail = 'HTTP ${response.statusCode}';
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map) {
        // Storage errors look like
        // {"statusCode":"403","error":"Unauthorized",
        //  "message":"new row violates row-level security policy"}
        // (sometimes wrapped in an HTTP 400), so prefer the body's
        // own statusCode/message over the transport status.
        final status = decoded['statusCode'] ?? response.statusCode;
        final error = decoded['error'];
        final message = decoded['message'];
        detail = [
          '$status',
          if (error is String && error.isNotEmpty) error,
          if (message is String && message.isNotEmpty) message,
        ].join(': ');
      } else if (response.body.trim().isNotEmpty) {
        detail = 'HTTP ${response.statusCode}: ${response.body.trim()}';
      }
    } on FormatException {
      if (response.body.trim().isNotEmpty) {
        detail = 'HTTP ${response.statusCode}: ${response.body.trim()}';
      }
    }
    // Keep snackbars (and screenshots) readable.
    if (detail.length > 220) detail = '${detail.substring(0, 220)}…';
    return ProductImageStorageException(detail: detail);
  }

  final String detail;

  @override
  String toString() => 'ProductImageStorageException($detail)';
}
