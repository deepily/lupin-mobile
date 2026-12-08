import 'dart:async';

/// Returns a stream that emits [current] on subscribe and then follows [source].
///
/// The replay and the subscription to [source] happen in one synchronous block, so no event can fall between them.
/// Each listen gets its own single-subscription stream; [source] is usually a broadcast stream.
///
/// Ensures:
///   - the first event a listener receives is the value of [current] at the moment it subscribed
///   - every later event and error of [source] is forwarded in order
///   - cancelling the returned stream cancels its subscription to [source]
Stream<T> replayThenFollow<T>( T Function() current, Stream<T> source ) {
  late StreamController<T> out;
  StreamSubscription<T>?   sub;
  out = StreamController<T>(
    onListen: () {
      out.add( current() );
      sub = source.listen( out.add, onError: out.addError );
    },
    onCancel: () async {
      await sub?.cancel();
      sub = null;
    },
  );
  return out.stream;
}
