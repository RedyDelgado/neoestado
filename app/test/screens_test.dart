import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neoestado/favorites.dart';
import 'package:neoestado/models.dart';
import 'package:neoestado/screens/preferences_screen.dart';
import 'package:neoestado/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  Future<void> card(WidgetTester tester, Map<String, dynamic> item, {required bool job, double text = 1}) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(text)),
        child: Scaffold(body: SingleChildScrollView(child: ItemCard(item: FeedItem.fromJson(item), job: job))),
      ),
    ));
  }

  testWidgets('el monto usa coma para los miles, como los sueldos', (tester) async {
    await card(tester, {'id': 'm-1', 'titulo': 'Cemento', 'monto': 1234567}, job: false);
    expect(find.text('S/ 1,234,567'), findsOneWidget);
  });

  testWidgets('un sueldo largo con fecha entra en un celular angosto y con letra grande', (tester) async {
    await card(tester, {
      'id': 'e-1',
      'titulo': 'Ingeniero civil',
      'sueldo': 'S/ 11,400 – S/ 21,599',
      'cierre': DateTime.now().add(const Duration(hours: 30)).toIso8601String(),
      'nuevo': true,
    }, job: true, text: 1.5);
    expect(tester.takeException(), isNull);
  });

  testWidgets('las fuentes oficiales están todas a la vista (Google Play)', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: SingleChildScrollView(child: FuentesOficiales()))));
    for (final portal in ['prod4.seace.gob.pe', 'prod6.seace.gob.pe', 'cotizaciones.uniq.edu.pe', 'mtpe-candidatos.empleosperu.gob.pe', 'app.servir.gob.pe']) {
      expect(find.textContaining(portal, findRichText: true), findsOneWidget, reason: portal);
    }
  });

  test('al eliminar la cuenta no queda nada guardado en el celular', () async {
    SharedPreferences.setMockInitialValues({});
    await Favorites.toggle(FeedItem.fromJson({'id': 'm-1', 'titulo': 'Cemento'}));
    await Favorites.load();
    expect(Favorites.has('m-1'), isTrue);
    await Favorites.clear();
    await Favorites.load();
    expect(Favorites.items.value, isEmpty);
  });

  testWidgets('guardar agrega lo escrito sin tocar «+» y avisa si no se puede', (tester) async {
    final account = Account.fromJson({
      'limits': {'keywords': 1},
      'preferences': {
        'purchases': {'enabled': true},
        'jobs': {'enabled': false},
      },
    });
    await tester.pumpWidget(MaterialApp(home: PreferencesScreen(account: account)));
    await tester.enterText(find.byType(TextField).first, 'cemento, fierro');
    await tester.ensureVisible(find.text('Guardar'));
    await tester.tap(find.text('Guardar'));
    await tester.pump();
    expect(find.text('Revisa lo marcado en rojo.'), findsOneWidget); // pasa del límite: no se guarda ni se pierde

    final key = GlobalKey<TagEditorState>();
    var values = <String>[];
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: TagEditor(key: key, label: 'Palabras', hint: '', values: values, onChanged: (v) => values = v)),
    ));
    await tester.enterText(find.byType(TextField), 'cemento');
    expect(key.currentState!.commit(), isTrue);
    expect(values, ['cemento']);
  });
}
