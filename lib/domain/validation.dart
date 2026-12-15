/// Lança [ArgumentError] com [message] quando [condition] é falsa.
void ensure(bool condition, String message) {
  if (!condition) {
    throw ArgumentError(message);
  }
}