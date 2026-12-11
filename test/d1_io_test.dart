import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myapp/io/d1_io.dart';
import 'package:myapp/model/meme_template.dart';
import 'package:test/test.dart';

void main() {
  final meme = MemeTemplate(
    id: 'id-1',
    title: "It's a meme",
    originalImageUrl: 'https://i.imgflip.com/a.jpg',
    detailUrl: 'https://imgflip.com/memetemplate/a',
    source: 'imgflip',
    needRotate: true,
    crawledAt: DateTime.utc(2026, 12, 12),
  );

  D1Io io(MockClientHandler handler) => D1Io(
        accountId: 'acc',
        databaseId: 'db',
        apiToken: 'token',
        client: MockClient(handler),
      );

  test('save sends the meme to the D1 query endpoint', () async {
    late http.Request sent;
    await io((request) async {
      sent = request;
      return http.Response('{"success":true}', 200);
    }).save(table: 'trending_meme', data: meme);

    expect(sent.url.path, '/client/v4/accounts/acc/d1/database/db/query');
    expect(sent.headers['Authorization'], 'Bearer token');
    final params = jsonDecode(sent.body)['params'];
    expect(params, [
      'id-1',
      "It's a meme",
      'https://i.imgflip.com/a.jpg',
      'https://imgflip.com/memetemplate/a',
      'imgflip',
      null,
      null,
      1,
      '2026-12-12T00:00:00.000Z',
    ]);
  });

  test('save throws when D1 rejects the query', () {
    final failing = io((_) async => http.Response('{"success":false}', 403));
    expect(failing.save(table: 'trending_meme', data: meme), throwsException);
  });
}
