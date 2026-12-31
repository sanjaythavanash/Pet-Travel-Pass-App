/// Typed error thrown when local persistence operations fail.
class StorageException implements Exception {
  const StorageException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => cause == null
      ? 'StorageException: $message'
      : 'StorageException: $message ($cause)';
}
