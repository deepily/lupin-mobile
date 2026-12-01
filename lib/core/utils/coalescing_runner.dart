import 'dart:async';

/// Runs one async pass at a time; a request during a pass earns exactly one more pass.
///
/// The log file writer and the lifecycle log flush share it. Requests that arrive while a
/// pass runs are folded into a single follow-up pass, so a burst never queues a pile of them.
class CoalescingRunner {
  final Future<void> Function() _pass;
  Future<void>? _running;
  bool _again = false;

  /// Creates a runner for [_pass].
  CoalescingRunner( this._pass );

  /// True while a pass, or its follow-up, is running.
  bool get isRunning => _running != null;

  /// Starts a pass, or asks the running one to run once more when it ends.
  ///
  /// A pass may call [run] on its own runner to ask for another pass.
  ///
  /// Ensures:
  ///   - with nothing running, starts a pass and returns a future that completes when the passes end
  ///   - with a pass running, marks one more pass and returns that same future
  ///   - a pass that throws ends the run; the future completes with that error and the runner is idle again
  Future<void> run() {
    final running = _running;
    if ( running != null ) {
      _again = true;
      return running;
    }
    // The future is published before the first pass starts, so a pass that calls [run]
    // before its first await joins this run instead of starting a second loop.
    final done = Completer<void>();
    _running   = done.future;
    _loop( done );
    return done.future;
  }

  Future<void> _loop( Completer<void> done ) async {
    try {
      do {
        _again = false;
        await _pass();
      } while ( _again );
      _running = null;
      done.complete();
    } catch ( e, st ) {
      _running = null;
      done.completeError( e, st );
    }
  }
}
