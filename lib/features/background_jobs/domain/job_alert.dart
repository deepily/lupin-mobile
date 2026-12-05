import '../data/job_models.dart';

/// The job a server job alert names, read from the alert's text.
///
/// The arbiter's job alert watcher writes `Background job <name> is <STATE>: <reason>`.
/// The name is the job's title, or `<title> (<target>)` for one target of a job.
class JobAlert {
  /// The name as the alert wrote it: the title, with the target in brackets for a target.
  final String name;

  /// Creates an alert for [name].
  const JobAlert( this.name );

  // The name runs to the last " is <STATE>:", so a title holding " is " still reads whole.
  static final RegExp _pattern =
      RegExp( r"^Background job (.+) is (FAILING|SILENT|BEHIND|UNKNOWN|HEALTHY):" );

  /// Reads the job a notification names, or null when it is not a job alert.
  ///
  /// Ensures:
  ///   - returns null unless [type] is `alert` and [message] has the watcher's shape
  ///   - a message the server cut short before the state returns null
  static JobAlert? parse( String type, String message ) {
    if ( type != "alert" ) return null;
    final match = _pattern.firstMatch( message );
    return match == null ? null : JobAlert( match.group( 1 )! );
  }

  /// Whether [entry] is the job or target this alert names.
  ///
  /// Ensures:
  ///   - a job row matches on its title alone; a target row on `<title> (<target>)`
  bool matches( JobEntry entry ) =>
      entry.target == null ? entry.title == name : "${ entry.title } (${ entry.target })" == name;

  @override
  bool operator ==( Object other ) => other is JobAlert && other.name == name;

  @override
  int get hashCode => name.hashCode;
}
