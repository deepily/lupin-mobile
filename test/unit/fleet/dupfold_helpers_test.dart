import 'package:flutter_test/flutter_test.dart';
import 'package:lupin_mobile/core/di/service_locator.dart';
import 'package:lupin_mobile/features/fleet/data/task_verbs.dart';
import 'package:lupin_mobile/features/fleet/domain/unsent_write.dart';
import 'package:lupin_mobile/features/fleet_status/data/fleet_repository.dart';
import 'package:lupin_mobile/services/notification_filter/progress_group_collapse.dart';

class _Probe {}

/// The helpers that replaced duplicated code in the two task panes and the focus chat.
void main() {
  group( 'unsent-write helpers', () {
    const first  = UnsentWrite( taskId: 'a', label: 'Priority', priority: 'P1' );
    const second = UnsentWrite( taskId: 'a', label: 'Owner', ownerPersona: 'tiffany' );

    test( 'withUnsentWrite replaces a write on the same row and keeps others', () {
      const other = UnsentWrite( taskId: 'b', label: 'Owner', ownerPersona: 'x' );
      final map   = withUnsentWrite( withUnsentWrite( { 'b': other }, first ), second );
      expect( map.keys.toSet(), { 'a', 'b' } );
      expect( map[ 'a' ], second );
    } );

    test( 'withUnsentWrite does not mutate its input', () {
      final input = <String, UnsentWrite>{};
      withUnsentWrite( input, first );
      expect( input, isEmpty );
    } );

    test( 'unsentLabelOf reads the label or null', () {
      expect( unsentLabelOf( { 'a': first }, 'a' ), 'Priority' );
      expect( unsentLabelOf( { 'a': first }, 'zzz' ), isNull );
    } );
  } );

  group( 'enabledVerbNeeds', () {
    test( 'matches the enabled entries of verbLegality, in order', () {
      for ( final status in [ 'queued', 'in_progress', 'not_approved', 'parked', 'done', null ] ) {
        final expected = verbLegality( status ).where( ( e ) => e.enabled ).map( ( e ) => e.needs ).toList();
        expect( enabledVerbNeeds( status ), expected, reason: 'status $status' );
      }
    } );

    test( 'a terminal row offers nothing', () {
      expect( enabledVerbNeeds( 'done' ), isEmpty );
    } );
  } );

  group( 'collapseGroupKey', () {
    test( 'a pending ask has no key, so it is never buried', () {
      expect( collapseGroupKey( responseRequested: true, progressGroupId: 'g' ), isNull );
    } );

    test( 'any other message uses its progress-group id', () {
      expect( collapseGroupKey( responseRequested: false, progressGroupId: 'g' ), 'g' );
      expect( collapseGroupKey( responseRequested: false, progressGroupId: null ), isNull );
    } );
  } );

  group( 'ServiceLocator.maybeGet', () {
    tearDown( () async => ServiceLocator.reset() );

    test( 'returns null when nothing is registered', () async {
      await ServiceLocator.reset();
      expect( ServiceLocator.maybeGet<_Probe>(), isNull );
    } );

    test( 'returns the registered instance', () async {
      await ServiceLocator.reset();
      final probe = _Probe();
      ServiceLocator.instance.registerSingleton<_Probe>( probe );
      expect( ServiceLocator.maybeGet<_Probe>(), same( probe ) );
    } );
  } );

  group( 'readReassignTargets', () {
    test( 'a null fleet reads as null and does not throw', () async {
      expect( await readReassignTargets( null ), isNull );
    } );
  } );
}
