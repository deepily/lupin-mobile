import 'package:flutter/material.dart';

import '../../../core/di/service_locator.dart';
import '../../fleet/presentation/pane_host_screen.dart';
import '../domain/background_jobs_bloc.dart';
import '../domain/job_alert.dart';
import 'background_jobs_pane.dart';

/// The Background Jobs screen, opened on the job [focus] names when it is given.
///
/// Home, the Focus drawer and a job alert tap all open the pane through here, each with a
/// fresh route-scoped bloc.
Widget backgroundJobsScreen( { JobAlert? focus } ) => PaneHostScreen<BackgroundJobsBloc>(
  title       : "Background Jobs",
  pane        : BackgroundJobsPane( focus: focus ),
  blocFactory : ( _ ) => ServiceLocator.buildBackgroundJobsBloc(),
);

/// Opens Background Jobs on the job a tapped alert names.
///
/// Ensures:
///   - pushes one route; a name with no matching job opens the pane at the top
void openJobAlert( BuildContext context, JobAlert alert ) {
  Navigator.of( context ).push( MaterialPageRoute( builder: ( _ ) => backgroundJobsScreen( focus: alert ) ) );
}

/// Makes [child] open Background Jobs on tap when the notification is a job alert.
///
/// Any other notification gets [child] back unchanged, so wrapping every card is safe.
class JobAlertTap extends StatelessWidget {
  /// The notification's kind, such as `alert`.
  final String type;

  /// The notification's text, which names the job.
  final String message;

  /// The card or bubble to make tappable.
  final Widget child;

  /// Creates the wrapper.
  const JobAlertTap( { super.key, required this.type, required this.message, required this.child } );

  @override
  Widget build( BuildContext context ) {
    final alert = JobAlert.parse( type, message );
    if ( alert == null ) return child;
    return InkWell( onTap: () => openJobAlert( context, alert ), child: child );
  }
}
