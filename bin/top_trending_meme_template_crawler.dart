import 'package:myapp/crawler/img_flip_crawler.dart';
import 'package:myapp/io/d1_io.dart';
import 'package:myapp/util/run_with_retry.dart';

Future<void> main() => runWithRetry(_crawl);

Future<void> _crawl() async {
  final d1 = D1Io.fromEnvironment();
  final imgFlipCrawler = ImgFlipCrawler(
    templateUrl: 'https://imgflip.com/memetemplates?sort=top-new&page=',
  );
  final found = await imgFlipCrawler.start(
    onMemeTemplateFound: (memeTemplate) =>
        d1.save(table: 'trending_meme', data: memeTemplate),
  );
  if (found.isEmpty) {
    throw Exception('No meme template found, imgflip may have blocked us');
  }
  print('✅✅✅ Done crawling meme templates');
}
