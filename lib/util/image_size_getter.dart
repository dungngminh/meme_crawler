import 'package:http/http.dart' as http;
import 'package:image_size_getter/image_size_getter.dart';

abstract class ImageSizeGetterUtil {
  /// Downloads the whole image instead of range requests, because the
  /// content-length that imgflip sends for HEAD can exceed the real file size.
  static Future<Size?> getImageSize(String imageUrl) async {
    try {
      final response = await http.get(Uri.parse(imageUrl));
      final size =
          ImageSizeGetter.getSizeResult(MemoryInput(response.bodyBytes)).size;
      print('🖼️ Size of $imageUrl: $size');
      return size;
    } catch (e) {
      print('❌ Error getting image $imageUrl: $e');
      return null;
    }
  }
}
