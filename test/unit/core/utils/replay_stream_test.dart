import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:lupin_mobile/core/utils/replay_stream.dart';

void main() {
  test( 'replays the current value first, then follows the source in order', () async {
    final src  = StreamController<int>.broadcast();
    var   now  = 1;
    final got  = <int>[];
    final sub  = replayThenFollow( () => now, src.stream ).listen( got.add );
    await Future<void>.delayed( Duration.zero );
    now = 2; src.add( 2 );
    now = 3; src.add( 3 );
    await Future<void>.delayed( Duration.zero );
    expect( got, [ 1, 2, 3 ] );
    await sub.cancel();
    await src.close();
  } );

  test( 'reads the current value at subscribe time, not at creation', () async {
    final src    = StreamController<bool>.broadcast();
    var   now    = false;
    final stream = replayThenFollow( () => now, src.stream );
    now = true;
    expect( await stream.first, isTrue );
    await src.close();
  } );

  test( 'an event added in the same turn as the subscribe is not lost', () async {
    // The no-gap guarantee: the source subscription is taken in the same synchronous block as the replay.
    final src = StreamController<int>.broadcast();
    final got = <int>[];
    final sub = replayThenFollow( () => 0, src.stream ).listen( got.add );
    src.add( 1 );
    await Future<void>.delayed( Duration.zero );
    expect( got, [ 0, 1 ] );
    await sub.cancel();
    await src.close();
  } );

  test( 'forwards errors and cancels the source subscription on cancel', () async {
    final src    = StreamController<int>.broadcast();
    final errors = <Object>[];
    final sub    = replayThenFollow( () => 0, src.stream ).listen( ( _ ) {}, onError: errors.add );
    await Future<void>.delayed( Duration.zero );
    expect( src.hasListener, isTrue );
    src.addError( StateError( 'x' ) );
    await Future<void>.delayed( Duration.zero );
    expect( errors.single, isA<StateError>() );
    await sub.cancel();
    expect( src.hasListener, isFalse );
    await src.close();
  } );

  test( 'each listener gets its own replay', () async {
    final src = StreamController<int>.broadcast();
    var   now = 5;
    final s   = replayThenFollow( () => now, src.stream );
    expect( await s.first, 5 );
    now = 6;
    expect( await replayThenFollow( () => now, src.stream ).first, 6 );
    await src.close();
  } );
}
