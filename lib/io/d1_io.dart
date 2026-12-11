import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:myapp/model/meme_template.dart';

/// Saves meme templates to Cloudflare D1 through its REST API.
class D1Io {
  D1Io({
    required String accountId,
    required String databaseId,
    required String apiToken,
    http.Client? client,
  })  : _url = Uri.https('api.cloudflare.com',
            '/client/v4/accounts/$accountId/d1/database/$databaseId/query'),
        _apiToken = apiToken,
        _client = client ?? http.Client();

  factory D1Io.fromEnvironment() {
    String env(String name) {
      final value = Platform.environment[name];
      if (value == null || value.isEmpty) {
        throw Exception('Please provide $name');
      }
      return value;
    }

    return D1Io(
      accountId: env('CLOUDFLARE_ACCOUNT_ID'),
      databaseId: env('CLOUDFLARE_D1_DATABASE_ID'),
      apiToken: env('CLOUDFLARE_API_TOKEN'),
    );
  }

  final Uri _url;
  final String _apiToken;
  final http.Client _client;

  /// Inserts [data], or updates the row that has the same `detailUrl`.
  ///
  /// Throws when D1 rejects the query, so a broken database fails the CI run.
  Future<void> save({required String table, required MemeTemplate data}) async {
    final response = await _client.post(
      _url,
      headers: {
        'Authorization': 'Bearer $_apiToken',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'sql': _upsertSql(table),
        'params': [
          data.id,
          data.title,
          data.originalImageUrl,
          data.detailUrl,
          data.source,
          data.imageWidth,
          data.imageHeight,
          switch (data.needRotate) { null => null, true => 1, false => 0 },
          data.crawledAt.toIso8601String(),
        ],
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(
          'Failed to save "${data.title}": ${response.statusCode} ${response.body}');
    }
    print('✅ Saved "${data.title}" successfully');
  }

  /// An unmeasured image size is null and must not erase a known one.
  static String _upsertSql(String table) => '''
INSERT INTO $table (id, title, originalImageUrl, detailUrl, source, imageWidth, imageHeight, needRotate, crawledAt)
VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
ON CONFLICT (detailUrl) DO UPDATE SET
  title = excluded.title,
  originalImageUrl = excluded.originalImageUrl,
  source = excluded.source,
  imageWidth = coalesce(excluded.imageWidth, imageWidth),
  imageHeight = coalesce(excluded.imageHeight, imageHeight),
  needRotate = coalesce(excluded.needRotate, needRotate),
  crawledAt = excluded.crawledAt''';
}
