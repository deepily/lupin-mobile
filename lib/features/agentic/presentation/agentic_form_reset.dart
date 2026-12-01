/// The reset every agentic job form sends when it opens.
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/agentic_submission_bloc.dart';
import '../domain/agentic_submission_event.dart';

/// Resets the shared submission bloc when a job form opens.
///
/// All nine forms share one [AgenticSubmissionBloc], so without the reset a form would
/// open showing the previous form's success or failure.
mixin AgenticFormResetOnOpen<T extends StatefulWidget> on State<T> {
  @override
  void initState() {
    super.initState();
    context.read<AgenticSubmissionBloc>().add( const AgenticFormReset() );
  }
}
