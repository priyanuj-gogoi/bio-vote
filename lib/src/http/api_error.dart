/// Typed HTTP exception mapped cleanly to JSON responses by Relic middleware.
final class ApiHttpException implements Exception {
  /// Creates an [ApiHttpException] with HTTP [statusCode] and error [detail].
  const ApiHttpException(this.statusCode, this.detail);

  /// HTTP status code returned to the client.
  final int statusCode;

  /// Human-readable error detail serialized under `detail`.
  final String detail;

  @override
  String toString() => 'ApiHttpException($statusCode): $detail';
}
