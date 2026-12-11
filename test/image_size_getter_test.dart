import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myapp/util/image_size_getter.dart';
import 'package:test/test.dart';

void main() {
  // 1x1 PNG.
  final png = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==');

  test('measures an image whose HEAD reports a wrong content-length', () async {
    // imgflip reports the size of the original file but serves a smaller one.
    final client = MockClient((request) async => request.method == 'HEAD'
        ? http.Response('', 200, headers: {
            'content-length': '${png.length + 1000}',
            'accept-ranges': 'bytes',
          })
        : http.Response.bytes(png, 200));

    final size = await http.runWithClient(
        () => ImageSizeGetterUtil.getImageSize('https://i.imgflip.com/a.png'),
        () => client);

    expect(size?.width, 1);
    expect(size?.height, 1);
  });
}
