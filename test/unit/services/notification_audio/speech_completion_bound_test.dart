import 'package:flutter_test/flutter_test.dart';

import 'package:lupin_mobile/services/notification_audio/notification_audio_service.dart';

void main() {
  test( 'is 30 s plus one second per 8 characters, rounded down', () {
    expect( speechCompletionBound( '' ),          const Duration( seconds: 30 ) );
    expect( speechCompletionBound( 'x' * 7 ),     const Duration( seconds: 30 ) );
    expect( speechCompletionBound( 'x' * 8 ),     const Duration( seconds: 31 ) );
    expect( speechCompletionBound( 'x' * 800 ),   const Duration( seconds: 130 ) );
  } );
}
