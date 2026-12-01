/// Readers for fields of a decoded JSON body, shared by the wire models and repositories.
library;

/// Returns [value] when it is a [T], and null otherwise.
T? asOrNull<T>( Object? value ) => value is T ? value : null;

/// Reads a list of strings, stringifying each element.
///
/// Ensures:
///   - a value that is not a list gives an empty list
List<String> stringList( Object? value ) =>
    value is List ? value.map( ( e ) => e.toString() ).toList() : const [];
