import 'package:flutter_test/flutter_test.dart';
import 'package:guitar/app.dart';
import 'package:guitar/core/constants/musical_constants.dart';
import 'package:guitar/data/chords_data.dart';
import 'package:guitar/data/strings_data.dart';
import 'package:guitar/data/lessons_data.dart';
import 'package:guitar/data/songs_data.dart';

void main() {
  test('Verify Musical Constants and guitar open tuning', () {
    expect(MusicalConstants.standardTuning.length, equals(6));
    expect(MusicalConstants.standardTuning[0].name, equals('Mi'));
    expect(MusicalConstants.standardTuning[0].octave, equals(4));
    expect(MusicalConstants.standardTuning[5].name, equals('Mi'));
    expect(MusicalConstants.standardTuning[5].octave, equals(2));
  });

  test('Verify Data Libraries integrity', () {
    expect(StringsData.strings.length, equals(6));
    expect(ChordsData.chords.length, greaterThanOrEqualTo(20));
    expect(LessonsData.lessons.length, greaterThanOrEqualTo(10));
    expect(SongsData.songs.length, greaterThanOrEqualTo(5));
  });

  testWidgets('GuitarLabApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const GuitarLabApp());
    expect(find.text('GuitarLab'), findsOneWidget);
    expect(find.text('Inicio'), findsOneWidget);
    expect(find.text('Aprender'), findsOneWidget);
    expect(find.text('Acordes'), findsOneWidget);
    expect(find.text('Canciones'), findsOneWidget);
    expect(find.text('Perfil'), findsOneWidget);
  });
}
