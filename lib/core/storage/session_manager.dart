/// Global session handler to avoid circular dependency between Dio and auth providers.
class SessionManager {
  SessionManager._();

  static Future<void> Function()? onUnauthorized;

  static Future<void> handleUnauthorized() async {
    await onUnauthorized?.call();
  }
}
