import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:record/record.dart';

import 'package:lupin_mobile/core/logging/logger.dart';
import 'package:lupin_mobile/services/asr/asr_service.dart';
import 'package:lupin_mobile/services/audio/lupin_media_handler.dart';
import '../../_helpers/drain_event_loop.dart';
import '../../../_helpers/fixture_loader.dart';

class _MockDio      extends Mock implements Dio {}
class _MockRecorder extends Mock implements AudioRecorder {}

class _Trace implements LogDestination {
  final lines = <String>[];
  @override
  void write( LogEntry entry ) {
    if ( entry.tag == LupinMediaHandler.logTag ) lines.add( entry.message );
  }
  @override
  Future<void> flush() async {}
}

void main() {
  group( 'AsrService (S4)', () {
    late _MockDio      dio;
    late _MockRecorder recorder;
    late Directory     tempDir;
    late AsrService    asr;

    setUpAll( () {
      registerFallbackValue( FormData() );
      registerFallbackValue( Options() );
      registerFallbackValue( const RecordConfig() );
      registerFallbackValue( AudioEncoder.wav );
    } );

    setUp( () async {
      dio      = _MockDio();
      recorder = _MockRecorder();
      tempDir  = await Directory.systemTemp.createTemp( 'asr-test-' );
      asr      = AsrService(
        dio             : dio,
        recorder        : recorder,
        tempDirProvider : () async => tempDir,
      );

      when( () => recorder.hasPermission() ).thenAnswer( ( _ ) async => true );
      when( () => recorder.isEncoderSupported( any() ) ).thenAnswer( ( _ ) async => true );
      when( () => recorder.start( any(), path: any( named: 'path' ) ) )
          .thenAnswer( ( _ ) async {} );
      when( () => recorder.cancel() ).thenAnswer( ( _ ) async {} );
    } );

    tearDown( () async {
      if ( tempDir.existsSync() ) await tempDir.delete( recursive: true );
    } );

    /// Start a capture, materialize the temp WAV the mock recorder "wrote",
    /// stub stop() to return its path. Returns the file.
    Future<File> startWithFile() async {
      await asr.startRecording();
      final path = verify( () => recorder.start( any(), path: captureAny( named: 'path' ) ) )
          .captured.single as String;
      final file = File( path )..writeAsBytesSync( [ 0x52, 0x49, 0x46, 0x46 ] );
      when( () => recorder.stop() ).thenAnswer( ( _ ) async => path );
      return file;
    }

    test( 'a stopped capture traces how long it was held, its size and its peak level', () async {
      Logger.resetForTesting();
      final trace = _Trace();
      Logger.addDestination( trace );
      addTearDown( Logger.resetForTesting );
      var samples = 0;
      when( () => recorder.getAmplitude() ).thenAnswer( ( _ ) async {
        samples++;
        return Amplitude( current: -18.0, max: -18.0 );
      } );

      final file = await startWithFile();
      await waitUntil( () => samples >= 1, "the 100 ms level sampler to read once" );
      await asr.stopToFile();

      expect( trace.lines.single, matches( RegExp( r'^capture: held=0\.\d\ds bytes=4 peakDb=-18\.0 samples=[1-9]$' ) ) );
      asr.discardPendingUpload( file.path );
    } );

    test( 'a recorder with no level still traces the capture, with peakDb=none', () async {
      Logger.resetForTesting();
      final trace = _Trace();
      Logger.addDestination( trace );
      addTearDown( Logger.resetForTesting );
      var tries = 0;
      when( () => recorder.getAmplitude() ).thenAnswer( ( _ ) async {
        tries++;
        throw StateError( 'not recording' );
      } );

      final file = await startWithFile();
      await waitUntil( () => tries >= 1, "the 100 ms level sampler to try once" );
      await asr.stopToFile();

      expect( trace.lines.single, contains( 'peakDb=none samples=0' ) );
      asr.discardPendingUpload( file.path );
    } );

    /// A `/api/v2/transcribe` 200 body carrying [text].
    Map<String, dynamic> v2( String text ) => {
      'transcription' : text,
      'trace'         : { 'stt_ms': 12.5, 'upload_bytes': 4 },
    };

    Response<dynamic> response( dynamic data, { int status = 200 } ) => Response(
      requestOptions : RequestOptions( path: AsrService.endpointPath ),
      data           : data,
      statusCode     : status,
    );

    test( 'AC-S4.1 — happy path: stop → multipart POST to /api/v2/transcribe with field name "file" → transcript', () async {
      final file = await startWithFile();
      when( () => dio.post<dynamic>(
        any(),
        data    : any( named: 'data' ),
        options : any( named: 'options' ),
      ) ).thenAnswer( ( _ ) async => response( v2( 'Focus mode voice chat test one two three.' ) ) );

      final transcript = await asr.stopAndTranscribe();

      expect( transcript, 'Focus mode voice chat test one two three.' );
      final captured = verify( () => dio.post<dynamic>(
        captureAny(),
        data    : captureAny( named: 'data' ),
        options : any( named: 'options' ),
      ) ).captured;
      expect( captured[ 0 ], '/api/v2/transcribe', reason: 'the v2 door (row fcebf532), not the pre-v2 upload-and-transcribe-wav' );
      final form = captured[ 1 ] as FormData;
      expect( form.files.single.key, 'file', reason: 'multipart field name pinned' );
      expect( file.existsSync(), isFalse, reason: 'temp WAV deleted after success' );
    } );

    test( 'AC-S4.2 — HTTP 500 → typed AsrException with statusCode; temp file deleted', () async {
      final file = await startWithFile();
      when( () => dio.post<dynamic>(
        any(),
        data    : any( named: 'data' ),
        options : any( named: 'options' ),
      ) ).thenThrow( DioException(
        requestOptions : RequestOptions( path: AsrService.endpointPath ),
        response       : response( 'boom', status: 500 ),
        type           : DioExceptionType.badResponse,
      ) );

      await expectLater(
        asr.stopAndTranscribe(),
        throwsA( isA<AsrException>()
            .having( ( e ) => e.statusCode, 'statusCode', 500 ) ),
      );
      expect( file.existsSync(), isFalse, reason: 'temp WAV deleted after failure' );
    } );

    test( 'AC-S4.2 — network error (no response) → typed AsrException; temp file deleted', () async {
      final file = await startWithFile();
      when( () => dio.post<dynamic>(
        any(),
        data    : any( named: 'data' ),
        options : any( named: 'options' ),
      ) ).thenThrow( DioException(
        requestOptions : RequestOptions( path: AsrService.endpointPath ),
        type           : DioExceptionType.connectionError,
      ) );

      await expectLater( asr.stopAndTranscribe(), throwsA( isA<AsrException>() ) );
      expect( file.existsSync(), isFalse );
    } );

    test( 'AC-S4.2 ext (F-S4-S3-2b) — HTTP 200 with an EMPTY transcript ALSO throws; never returns the empty string', () async {
      final file = await startWithFile();
      when( () => dio.post<dynamic>(
        any(),
        data    : any( named: 'data' ),
        options : any( named: 'options' ),
      ) ).thenAnswer( ( _ ) async => response( v2( '   ' ) ) );

      await expectLater(
        asr.stopAndTranscribe(),
        throwsA( isA<AsrException>()
            .having( ( e ) => e.message, 'message', contains( 'empty' ) ) ),
      );
      expect( file.existsSync(), isFalse );
    } );

    test( 'v2 — a 422 (empty upload or no speech) is the empty-transcript error, not a transport error', () async {
      final file = await startWithFile();
      when( () => dio.post<dynamic>(
        any(),
        data    : any( named: 'data' ),
        options : any( named: 'options' ),
      ) ).thenThrow( DioException(
        requestOptions : RequestOptions( path: AsrService.endpointPath ),
        response       : response( { 'detail': 'No speech was recognised.' }, status: 422 ),
        type           : DioExceptionType.badResponse,
      ) );

      await expectLater(
        asr.stopAndTranscribe(),
        throwsA( isA<AsrException>()
            .having( ( e ) => e.statusCode, 'statusCode', 422 )
            .having( ( e ) => e.message, 'message', contains( 'empty' ) ) ),
      );
      expect( file.existsSync(), isFalse );
    } );

    group( 'row f487ad9a — the server\'s 1 Dec error replies, from the contract fixture', () {
      final errors = loadFixture( 'asr/transcribe_endpoint_contract.json' )[ 'error_replies' ]
          as Map<String, dynamic>;

      void replyWith( Map<String, dynamic> reply ) {
        when( () => dio.post<dynamic>(
          any(),
          data    : any( named: 'data' ),
          options : any( named: 'options' ),
        ) ).thenThrow( DioException(
          requestOptions : RequestOptions( path: AsrService.endpointPath ),
          response       : response( { 'detail': reply[ 'detail' ] }, status: reply[ 'status' ] as int ),
          type           : DioExceptionType.badResponse,
        ) );
      }

      test( 'a 422 "no speech" shows the same silence message as an empty 200', () async {
        final file = await startWithFile();
        replyWith( errors[ 'no_speech' ] as Map<String, dynamic> );

        await expectLater(
          asr.stopAndTranscribe(),
          throwsA( isA<AsrException>()
              .having( ( e ) => e.statusCode, 'statusCode', 422 )
              .having( ( e ) => e.message, 'message', AsrService.emptyTranscriptMessage ) ),
        );
        expect( file.existsSync(), isFalse );
      } );

      test( 'the fixed 500 detail is a typed upload failure, not the silence message', () async {
        final file = await startWithFile();
        replyWith( errors[ 'failure' ] as Map<String, dynamic> );

        await expectLater(
          asr.stopAndTranscribe(),
          throwsA( isA<AsrException>()
              .having( ( e ) => e.statusCode, 'statusCode', 500 )
              .having( ( e ) => e.message, 'message', isNot( AsrService.emptyTranscriptMessage ) ) ),
        );
        expect( file.existsSync(), isFalse );
      } );
    } );

    test( 'v2 — a 503 (GPU busy) tells the user to try again', () async {
      await startWithFile();
      when( () => dio.post<dynamic>(
        any(),
        data    : any( named: 'data' ),
        options : any( named: 'options' ),
      ) ).thenThrow( DioException(
        requestOptions : RequestOptions( path: AsrService.endpointPath ),
        response       : response( { 'detail': 'busy' }, status: 503 ),
        type           : DioExceptionType.badResponse,
      ) );

      await expectLater(
        asr.stopAndTranscribe(),
        throwsA( isA<AsrException>()
            .having( ( e ) => e.statusCode, 'statusCode', 503 )
            .having( ( e ) => e.message, 'message', contains( 'Try again' ) ) ),
      );
    } );

    test( 'v2 — transcriptFrom reads the transcription field and refuses the old bare-string body', () {
      expect( AsrService.transcriptFrom( v2( 'hello' ) ), 'hello' );
      expect( () => AsrService.transcriptFrom( 'hello' ), throwsA( isA<AsrException>() ),
          reason: 'a bare string is the pre-v2 shape; accepting it would hide a wrong endpoint' );
      expect( () => AsrService.transcriptFrom( { 'text': 'hello' } ), throwsA( isA<AsrException>() ) );
    } );

    test( 'AC-S4.3 — cancel discards the recording: no upload fired, temp file removed', () async {
      final file = await startWithFile();

      await asr.cancelRecording();

      verify( () => recorder.cancel() ).called( 1 );
      verifyNever( () => dio.post<dynamic>(
        any(),
        data    : any( named: 'data' ),
        options : any( named: 'options' ),
      ) );
      expect( file.existsSync(), isFalse, reason: 'belt: service deletes even if recorder.cancel() did not' );
    } );

    test( 'denied mic permission → typed AsrException before any recorder start', () async {
      when( () => recorder.hasPermission() ).thenAnswer( ( _ ) async => false );

      await expectLater(
        asr.startRecording(),
        throwsA( isA<AsrException>()
            .having( ( e ) => e.message, 'message', contains( 'permission' ) ) ),
      );
      verifyNever( () => recorder.start( any(), path: any( named: 'path' ) ) );
    } );

    test( 'F-S4-IMPL-1 — recorder stop() THROW surfaces as the typed AsrException; temp file cleaned, no upload', () async {
      final file = await startWithFile();
      when( () => recorder.stop() ).thenThrow( Exception( 'native recorder crash' ) );

      await expectLater(
        asr.stopAndTranscribe(),
        throwsA( isA<AsrException>()
            .having( ( e ) => e.message, 'message', contains( 'failed to stop' ) ) ),
      );
      expect( file.existsSync(), isFalse );
      verifyNever( () => dio.post<dynamic>(
        any(),
        data    : any( named: 'data' ),
        options : any( named: 'options' ),
      ) );
    } );

    test( 'recorder stop() returns null and no active path → typed AsrException', () async {
      when( () => recorder.stop() ).thenAnswer( ( _ ) async => null );

      await expectLater( asr.stopAndTranscribe(), throwsA( isA<AsrException>() ) );
      verifyNever( () => dio.post<dynamic>(
        any(),
        data    : any( named: 'data' ),
        options : any( named: 'options' ),
      ) );
    } );
  } );
}
