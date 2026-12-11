import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:http/retry.dart';

/// Runs [body] with HTTP requests that retry on network and server errors, so
/// one hiccup does not stop a crawl of several hours.
Future<void> runWithRetry(Future<void> Function() body) => http.runWithClient(
      body,
      () => RetryClient(
        IOClient(),
        when: (response) =>
            response.statusCode == 429 || response.statusCode >= 500,
        whenError: (_, __) => true,
      ),
    );
