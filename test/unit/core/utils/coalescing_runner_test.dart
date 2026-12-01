import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:lupin_mobile/core/utils/coalescing_runner.dart';

// Row d7d47eb3, finding d-22c8fea74b: the log writer and the lifecycle flush share this runner.
void main() {
  test( 'a single run makes one pass and leaves the runner idle', () async {
    var passes = 0;
    final runner = CoalescingRunner( () async => passes++ );

    await runner.run();

    expect( passes, 1 );
    expect( runner.isRunning, isFalse );
  } );

  test( 'any number of requests during a pass fold into exactly one more pass', () async {
    var passes = 0;
    final gate = Completer<void>();
    late final CoalescingRunner runner;
    runner = CoalescingRunner( () async {
      passes++;
      if ( passes == 1 ) await gate.future;
    } );

    final first = runner.run();
    final second = runner.run();
    runner.run();
    runner.run();
    expect( identical( first, second ), isTrue, reason: 'a request mid-pass joins the running future' );
    expect( runner.isRunning, isTrue );

    gate.complete();
    await first;

    expect( passes, 2 );
    expect( runner.isRunning, isFalse );
  } );

  test( 'a pass may ask for one more pass by calling run on its own runner', () async {
    var passes = 0;
    late final CoalescingRunner runner;
    runner = CoalescingRunner( () async {
      passes++;
      await Future<void>.delayed( Duration.zero );
      if ( passes < 3 ) runner.run();
    } );

    await runner.run();

    expect( passes, 3 );
  } );

  // Clayton's review: a pass that called run before its first await started a second loop.
  test( 'a pass that calls run before its first await never runs beside itself', () async {
    var passes  = 0;
    var active  = 0;
    var maxSeen = 0;
    late final CoalescingRunner runner;
    runner = CoalescingRunner( () async {
      passes++;
      active++;
      if ( active > maxSeen ) maxSeen = active;
      if ( passes < 3 ) runner.run();
      await Future<void>.delayed( Duration.zero );
      active--;
    } );

    await runner.run();

    expect( maxSeen, 1 );
    expect( passes, 3 );
  } );

  test( 'a pass that throws ends the run with that error, and the next run starts fresh', () async {
    var passes = 0;
    final runner = CoalescingRunner( () async {
      passes++;
      if ( passes == 1 ) throw StateError( 'disk full' );
    } );

    await expectLater( runner.run(), throwsStateError );
    expect( runner.isRunning, isFalse );

    await runner.run();
    expect( passes, 2 );
  } );
}
