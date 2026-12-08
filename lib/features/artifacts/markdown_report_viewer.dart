
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

import '../../services/artifacts/io_file_service.dart';
import '../../shared/widgets/error_snack_bar.dart';

/// Shows a markdown report with a share action.
class MarkdownReportViewer extends StatelessWidget {
  /// The id of the job that produced the report.
  final String jobId;
  /// The markdown source to render.
  final String markdownText;

  /// Creates the viewer; the job id and markdown text are required.
  const MarkdownReportViewer( {
    super.key,
    required this.jobId,
    required this.markdownText,
  } );

  Future<void> _share( BuildContext context ) async {
    try {
      await IoFileService.shareText( markdownText, '$jobId-report.md' );
    } catch ( e ) {
      if ( context.mounted ) showErrorSnackBar( context, 'Share failed: $e' );
    }
  }

  @override
  Widget build( BuildContext context ) {
    return Scaffold(
      appBar: AppBar(
        title  : Text( 'Report — $jobId' ),
        actions: [
          IconButton(
            icon     : const Icon( Icons.share_outlined ),
            tooltip  : 'Share',
            onPressed: () => _share( context ),
          ),
        ],
      ),
      body: Markdown(
        data      : markdownText,
        selectable: true,
        padding   : const EdgeInsets.all( 16 ),
      ),
    );
  }
}
