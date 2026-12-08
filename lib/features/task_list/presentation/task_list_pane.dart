import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/testing/test_keys.dart';
import '../../fleet/data/task_row_model.dart';
import '../../fleet/data/task_verbs.dart';
import '../../fleet/presentation/pane_visibility_binding.dart';
import '../../fleet/presentation/task_row.dart';
import '../data/task_list_model.dart';
import '../domain/task_list_bloc.dart';
import "../../../shared/widgets/error_notice_banner.dart";
import 'task_group_header.dart';
import 'task_list_header.dart';

/// The Task List pane.
///
/// The route owns the visibility signal. `onPaneVisible` and `onPaneHidden` make
/// foreground-pane-only polling a mechanism, and without them this pane's timer runs
/// whichever destination is showing.
class TaskListPane extends StatefulWidget {
  /// Creates the pane; it reads its [TaskListBloc] from the route.
  const TaskListPane( { super.key } );

  @override
  State<TaskListPane> createState() => _TaskListPaneState();
}

class _TaskListPaneState extends State<TaskListPane>
    with PaneVisibilityBinding<TaskListPane, TaskListBloc> {
  // The pane is route-scoped, so it is on screen when built; the binding reports it
  // visible on the first frame, right after this starts the timer.
  @override
  void startPaneBloc( TaskListBloc bloc ) => bloc
    ..startPolling()
    ..startConnectivityRefresh();

  @override
  void initState() {
    super.initState();
    // Read the roster once on mount, not on every poll. It changes only when a seat is
    // spawned or reaped, while the board polls every 60 s on Wi-Fi, so riding the poll
    // would double the request count for a list that almost never moves.
    paneBloc.add( const TaskListRosterRequested() );
  }

  @override
  Widget build( BuildContext context ) {
    return BlocBuilder<TaskListBloc, TaskListState>(
      builder : ( context, state ) {
        final model = state.model;

        if ( model == null && state.loading ) {
          return const Center( child: CircularProgressIndicator() );
        }
        if ( state.error != null && model == null ) {
          return Center( child: Text( state.error! ) );
        }

        // The header sits above the list and above the empty state, because a lookup is
        // most useful when the ticket is not on the board.
        final header = TaskListHeader(
          countLabel   : model == null ? null : taskListCountLabel( model, DateTime.now() ),
          lookup       : context.read<TaskListBloc>().lookupTask,
          createTicket : context.read<TaskListBloc>().createTicket,
          assignees    : context.read<TaskListBloc>().newTicketAssignees,
        );

        // An empty list renders an empty state, not a blank screen, because a blank pane
        // and a broken pane look identical.
        if ( model == null || model.groups.isEmpty ) {
          return Column(
            children : [
              header,
              const Expanded(
                child : Center(
                  key   : Key( TestKeys.taskListEmptyState ),
                  child : Text( 'Nothing owed.' ),
                ),
              ),
            ],
          );
        }

        return Column(
          children : [
            header,
            if ( state.incomplete ) _incompleteBanner( context, state ),
            if ( state.error != null ) ErrorNoticeBanner(
              key     : const Key( TestKeys.taskListWriteNotice ),
              width   : double.infinity,
              padding : const EdgeInsets.symmetric( vertical: 8, horizontal: 16 ),
              message : state.error!,
            ),
            Expanded( child: _list( context, state, model ) ),
          ],
        );
      },
    );
  }

  // What the operator is told when a write did not land. A rolled-back write that says
  // nothing is a row that silently un-happens: the bloc sets `state.error` on a failed or
  // 202'd write, and without this notice the row would come back with no explanation on
  // a populated board. It matters more now that most verbs ask the operator for a reason,
  // since a 202 on a park throws away a quoted decisive sentence and would look like a
  // tap that missed. The 202 is not a failure: the request succeeded and the change did
  // not happen, so the operator is told it is pending review, neither failed nor done.
  // A short page must say so. `truncated` and `has_more` exist so a partial board cannot
  // pass for a complete one, and the web guards its row cap with a visible banner
  // instead of hoping the board stays small. Pagination was ruled out.
  Widget _incompleteBanner( BuildContext context, TaskListState state ) {
    return Container(
      key     : const Key( TestKeys.taskListIncompleteBanner ),
      width   : double.infinity,
      color   : Theme.of( context ).colorScheme.secondaryContainer,
      padding : const EdgeInsets.symmetric( vertical: 8, horizontal: 16 ),
      child   : Text( 'Showing part of the board — ${state.total} rows match.' ),
    );
  }

  // A `ListView.builder`, not a column of 500 built widgets. The query asks for up to 500
  // rows and each carries a disclosure surface, so building them all costs frame budget
  // for rows nobody has scrolled to. Groups and rows are flattened into one index space
  // so the whole pane is lazy; a `ListView` of `Column`s would build every row of every
  // expanded group up front.
  Widget _list( BuildContext context, TaskListState state, TaskListModel model ) {
    final items = _flatten( model, state.collapsed );

    return RefreshIndicator(
      // Pull-to-refresh: the gesture a phone user reaches for.
      onRefresh : () async =>
          context.read<TaskListBloc>().add( const TaskListRefreshRequested() ),
      child     : ListView.builder(
        key         : const Key( TestKeys.taskListView ),
        itemCount   : items.length,
        itemBuilder : ( context, i ) => _buildItem( context, state, items[ i ] ),
      ),
    );
  }

  Widget _buildItem( BuildContext context, TaskListState state, _Item item ) {
    if ( item.group != null ) {
      final label = item.group!.ownerPersona ?? 'Unassigned';
      return TaskGroupHeader(
        ownerLabel : label,
        count      : item.group!.tasks.length,
        expanded   : !state.collapsed.contains( label ),
        onToggle   : () =>
            context.read<TaskListBloc>().add( TaskListGroupToggled( label ) ),
      );
    }

    // Indented under its persona, not flush left: the left inset is the header's own text
    // start, so a row lines up under the name it belongs to and not under the chevron.
    return Padding(
      key     : Key( '${TestKeys.taskListRowIndentPrefix}${item.row!.id}' ),
      padding : const EdgeInsets.fromLTRB( TaskGroupHeader.textInset, 4, 16, 4 ),
      child   : TaskRow(
        model        : item.row!,
        verbs        : enabledVerbNeeds( item.row!.status ),
        ownerOptions : state.reassignTargets,
        // The row wears what the operator did that has not landed: visible state, not only
        // a notice, because the notice says "something failed" while they look at fifty
        // rows and their question is whether theirs landed.
        unsentLabel  : state.unsentLabelFor( item.row!.id ),
        // The row owns arming; the bloc owns the write and the rollback. Routing through an
        // event keeps the optimistic repaint and its undo in one place; a pane that wrote
        // directly would need a second rollback.
        onVerb : ( verb ) => context
            .read<TaskListBloc>()
            .add( TaskListVerbPressed( taskId: item.row!.id, verb: verb ) ),
        // The other door has its own event. Routing a field change through
        // `TaskListVerbPressed` would post it to the transition endpoint, which does not
        // understand a priority.
        onFieldChanged : ( { String? priority, String? ownerPersona } ) => context
            .read<TaskListBloc>()
            .add( TaskListFieldChanged(
              taskId       : item.row!.id,
              priority     : priority,
              ownerPersona : ownerPersona,
            ) ),
      ),
    );
  }

  // Flattens groups and rows into one lazy index space, honouring collapse.
  List<_Item> _flatten( TaskListModel model, Set<String> collapsed ) {
    final out = <_Item>[];
    for ( final group in model.groups ) {
      final label = group.ownerPersona ?? 'Unassigned';
      out.add( _Item.group( group ) );
      if ( collapsed.contains( label ) ) continue;
      for ( final row in group.tasks ) {
        out.add( _Item.row( row ) );
      }
    }
    return out;
  }
}

// One entry in the flattened list: a group header or a row.
class _Item {
  final TaskGroup? group;
  final TaskRowModel? row;

  const _Item.group( this.group ) : row = null;
  const _Item.row( this.row ) : group = null;
}
