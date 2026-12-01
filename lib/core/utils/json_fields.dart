/// Readers for fields of a decoded JSON body, shared by the wire models and repositories.
library;

/// Returns [value] when it is a [T], and null otherwise.
T? asOrNull<T>( Object? value ) => value is T ? value : null;

/// Reads a string field, or null when [value] is not a string or is empty.
String? nonEmptyString( Object? value ) => value is String && value.isNotEmpty ? value : null;

/// Reads a list of strings, stringifying each element.
///
/// Ensures:
///   - a value that is not a list gives an empty list
List<String> stringList( Object? value ) =>
    value is List ? value.map( ( e ) => e.toString() ).toList() : const [];

/// Reads a timestamp from a string, or null when it is not a parseable one.
///
/// A server or operator can send a malformed date, and one bad row must not fail a list.
/// A caller whose field may arrive as another type passes `value?.toString()`.
///
/// Ensures:
///   - a value that is not a string gives null
///   - [toLocal] converts the result to the device's time zone
DateTime? parseDateTime( Object? value, { bool toLocal = false } ) {
  final parsed = value is String ? DateTime.tryParse( value ) : null;
  return toLocal ? parsed?.toLocal() : parsed;
}

/// Reads the `detail` field of a FastAPI error body, or null when [body] is not a map.
///
/// FastAPI sends a string, a list or a map here, so each caller does its own formatting.
Object? fastApiDetail( Object? body ) => body is Map ? body[ "detail" ] : null;
