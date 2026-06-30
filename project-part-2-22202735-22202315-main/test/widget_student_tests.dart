import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:prjectcm/connectivity_module.dart';
import 'package:prjectcm/data/http_sns_datasource.dart';

import 'package:prjectcm/data/sqflite_sns_datasource.dart';
import 'package:prjectcm/location_module.dart';
import 'package:prjectcm/main.dart';
import 'package:prjectcm/models/hospital.dart';

import 'package:provider/provider.dart';
import 'package:testable_form_field/testable_form_field.dart';
import 'fake_connectivity_module.dart';
import 'fake_http_sns_datasource.dart';
import 'fake_location_module.dart';
import 'fake_sqflite_sns_datasource.dart';

void main() {
  runWidgetTests();
}
void runWidgetTests() {



  testWidgets('Insert evaluation and show detail', (WidgetTester tester) async {
    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider<HttpSnsDataSource>.value(value: FakeHttpSnsDataSource()),
        Provider<SqfliteSnsDataSource>.value(value: FakeSqfliteSnsDataSource()),
        Provider<LocationModule>.value(value: FakeLocationModule(latitude: 38.7580, longitude: -9.1531)),
        Provider<ConnectivityModule>.value(value: FakeConnectivityModule()),
      ],
      child: const MyApp(),
    ));


    await tester.pumpAndSettle(Duration(milliseconds: 200));


    await tester.pumpAndSettle(Duration(milliseconds: 200));

    var avaliacoesBottomBarItemFinder = find.byKey(
        Key('avaliacoes-bottom-bar-item'));
    expect(avaliacoesBottomBarItemFinder, findsOneWidget,
        reason: "Deveria existir um NavigationDestination com a key 'avaliacoes-bottom-bar-item'");
    await tester.tap(avaliacoesBottomBarItemFinder);
    await tester.pumpAndSettle();

    final Finder hospitalSelectionViewFinder = find.byKey(Key('evaluation-hospital-selection-field'));
    expect(hospitalSelectionViewFinder, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-hospital-selection-field'");
    expect(tester.widget(hospitalSelectionViewFinder), isA<TestableFormField<Hospital>>(),
        reason: "O widget com a key 'evaluation-hospital-selection-field' deveria ser um TestableFormField<Hospital>");
    TestableFormField<Hospital> hospitalSelectionFormField = tester.widget(hospitalSelectionViewFinder);

    final Finder ratingViewFinder = find.byKey(Key('evaluation-rating-field'));
    expect(ratingViewFinder, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-rating-field'");
    expect(tester.widget(ratingViewFinder), isA<TestableFormField<int>>(),
        reason: "O widget com a key 'evaluation-rating-field' deveria ser um TestableFormField<int>");
    TestableFormField<int> ratingFormField = tester.widget(ratingViewFinder);

    final Finder dateTimeViewFinder = find.byKey(Key('evaluation-datetime-field'));
    expect(dateTimeViewFinder, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-datetime-field'");
    expect(tester.widget(dateTimeViewFinder), isA<TestableFormField<DateTime>>(),
        reason: "O widget com a key 'evaluation-datetime-field' deveria ser um TestableFormField<DateTime>");
    TestableFormField<DateTime> dateTimeFormField = tester.widget(dateTimeViewFinder);

    final Finder commentViewFinder = find.byKey(Key('evaluation-comment-field'));
    expect(commentViewFinder, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-comment-field'");
    expect(tester.widget(commentViewFinder), isA<TestableFormField<String>>(),
        reason: "O widget com a key 'evaluation-comment-field' deveria ser um TestableFormField<String>");
    TestableFormField<String> commentFormField = tester.widget(commentViewFinder);


    final aHourAgo = DateTime.now().subtract(Duration(hours: 1));
    hospitalSelectionFormField.setValue(FakeHttpSnsDataSource().hospitals[0]);
    // ratingFormField.setValue(4);
    dateTimeFormField.setValue(aHourAgo);
    commentFormField.setValue("No comments");

    final Finder submitButtonViewFinder = find.byKey(Key('evaluation-form-submit-button'));
    expect(submitButtonViewFinder, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-form-submit-button'");
    await tester.tap(submitButtonViewFinder);
    await tester.pumpAndSettle();


    expect(find.textContaining('Preencha a avaliação'), findsOneWidget);


    expect(find.byType(SnackBar), findsOneWidget);
    await tester.pumpAndSettle(Duration(seconds: 5));

    ratingFormField.setValue(5);

    final Finder submitButtonViewFinder2 = find.byKey(Key('evaluation-form-submit-button'));
    expect(submitButtonViewFinder2, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-form-submit-button'");
    await tester.ensureVisible(submitButtonViewFinder2);
    await tester.tap(submitButtonViewFinder2);
    await tester.pumpAndSettle();



    var listBottomBarItemFinder = find.byKey(Key('lista-bottom-bar-item'));
    expect(listBottomBarItemFinder, findsOneWidget);
    await tester.tap(listBottomBarItemFinder);
    await tester.pumpAndSettle();


    final Finder listViewFinder = find.byKey(Key('list-view'));
    expect(listViewFinder, findsOneWidget);
    final Finder listTilesFinder = find.descendant(
        of: listViewFinder, matching: find.byType(ListTile));
    final tiles = List.from(tester.widgetList<ListTile>(listTilesFinder));
    expect(tiles.length, 2);

    await tester.tap(listTilesFinder.first);
    await tester.pumpAndSettle();

    expect(find.text('hospital 1'), findsAtLeastNWidgets(1),
        reason: "Deveria existir pelo menos um Text com o texto 'hospital 1' (primeiro elemento da lista)");

    final nowStr = DateFormat("dd/MM/yyyy HH:mm").format(aHourAgo);
    expect(find.text(nowStr), findsAtLeastNWidgets(1),
        reason: "Deveria existir pelo menos um Text com o texto '$nowStr' (data de uma das avaliações)");

    expect(find.text('No comments'), findsAtLeastNWidgets(1),
        reason: "Deveria existir pelo menos um Text com o texto 'No comments' (texto de uma das avaliações)");

  }
  );



  testWidgets('avaliacao sem data', (WidgetTester tester) async {
    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider<HttpSnsDataSource>.value(value: FakeHttpSnsDataSource()),
        Provider<SqfliteSnsDataSource>.value(value: FakeSqfliteSnsDataSource()),
        Provider<LocationModule>.value(value: FakeLocationModule()),
        Provider<ConnectivityModule>.value(value: FakeConnectivityModule()),
      ],
      child: const MyApp(),
    ));


    // have to wait for async initializations
    await tester.pumpAndSettle(Duration(milliseconds: 200));

    var avaliacoesBottomBarItemFinder = find.byKey(
        Key('avaliacoes-bottom-bar-item'));
    expect(avaliacoesBottomBarItemFinder, findsOneWidget,
        reason: "Deveria existir um NavigationDestination com a key 'avaliacoes-bottom-bar-item'");
    await tester.tap(avaliacoesBottomBarItemFinder);
    await tester.pumpAndSettle();

    final Finder hospitalSelectionViewFinder = find.byKey(Key('evaluation-hospital-selection-field'));
    expect(hospitalSelectionViewFinder, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-hospital-selection-field'");
    expect(tester.widget(hospitalSelectionViewFinder), isA<TestableFormField<Hospital>>(),
        reason: "O widget com a key 'evaluation-hospital-selection-field' deveria ser um TestableFormField<Hospital>");
    TestableFormField<Hospital> hospitalSelectionFormField = tester.widget(hospitalSelectionViewFinder);

    final Finder ratingViewFinder = find.byKey(Key('evaluation-rating-field'));
    expect(ratingViewFinder, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-rating-field'");
    expect(tester.widget(ratingViewFinder), isA<TestableFormField<int>>(),
        reason: "O widget com a key 'evaluation-rating-field' deveria ser um TestableFormField<int>");
    TestableFormField<int> ratingFormField = tester.widget(ratingViewFinder);

    final Finder dateTimeViewFinder = find.byKey(
        Key('evaluation-datetime-field'));
    expect(dateTimeViewFinder, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-datetime-field'");
    expect(
        tester.widget(dateTimeViewFinder), isA<TestableFormField<DateTime>>(),
        reason: "O widget com a key 'evaluation-datetime-field' deveria ser um TestableFormField<DateTime>");
    TestableFormField<DateTime> dateTimeFormField = tester.widget(
        dateTimeViewFinder);

    final Finder commentViewFinder = find.byKey(
        Key('evaluation-comment-field'));
    expect(commentViewFinder, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-comment-field'");
    expect(tester.widget(commentViewFinder), isA<TestableFormField<String>>(),
        reason: "O widget com a key 'evaluation-comment-field' deveria ser um TestableFormField<String>");
    TestableFormField<String> commentFormField = tester.widget(
        commentViewFinder);

    final aHourAgo = DateTime.now().subtract(Duration(hours: 1));
    hospitalSelectionFormField.setValue(FakeHttpSnsDataSource().hospitals[0]);
    ratingFormField.setValue(4);
    //dateTimeFormField.setValue(aHourAgo);
    commentFormField.setValue("No comments");


    final Finder submitButtonViewFinder = find.byKey(
        Key('evaluation-form-submit-button'));
    expect(submitButtonViewFinder, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-form-submit-button'");
    await tester.tap(submitButtonViewFinder);
    await tester.pumpAndSettle();

    // it should show a text near the field explaining the error
    expect(find.textContaining('Por favor insira a data e hora'), findsOneWidget);

    // it should show a snackbar telling a field is missing
    expect(find.byType(SnackBar), findsOneWidget);

    dateTimeFormField.setValue(aHourAgo);

    final Finder submitButtonViewFinder2 = find.byKey(
        Key('evaluation-form-submit-button'));
    expect(submitButtonViewFinder2, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-form-submit-button'");
    await tester.tap(submitButtonViewFinder2);
    await tester.pumpAndSettle();
  }
  );


  testWidgets('avaliacao sem rating', (WidgetTester tester) async {
    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider<HttpSnsDataSource>.value(value: FakeHttpSnsDataSource()),
        Provider<SqfliteSnsDataSource>.value(value: FakeSqfliteSnsDataSource()),
        Provider<LocationModule>.value(value: FakeLocationModule()),
        Provider<ConnectivityModule>.value(value: FakeConnectivityModule()),
      ],
      child: const MyApp(),
    ));


    // have to wait for async initializations
    await tester.pumpAndSettle(Duration(milliseconds: 200));

    var avaliacoesBottomBarItemFinder = find.byKey(
        Key('avaliacoes-bottom-bar-item'));
    expect(avaliacoesBottomBarItemFinder, findsOneWidget,
        reason: "Deveria existir um NavigationDestination com a key 'avaliacoes-bottom-bar-item'");
    await tester.tap(avaliacoesBottomBarItemFinder);
    await tester.pumpAndSettle();

    final Finder hospitalSelectionViewFinder = find.byKey(Key('evaluation-hospital-selection-field'));
    expect(hospitalSelectionViewFinder, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-hospital-selection-field'");
    expect(tester.widget(hospitalSelectionViewFinder), isA<TestableFormField<Hospital>>(),
        reason: "O widget com a key 'evaluation-hospital-selection-field' deveria ser um TestableFormField<Hospital>");
    TestableFormField<Hospital> hospitalSelectionFormField = tester.widget(hospitalSelectionViewFinder);

    final Finder ratingViewFinder = find.byKey(Key('evaluation-rating-field'));
    expect(ratingViewFinder, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-rating-field'");
    expect(tester.widget(ratingViewFinder), isA<TestableFormField<int>>(),
        reason: "O widget com a key 'evaluation-rating-field' deveria ser um TestableFormField<int>");


    final Finder dateTimeViewFinder = find.byKey(
        Key('evaluation-datetime-field'));
    expect(dateTimeViewFinder, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-datetime-field'");
    expect(
        tester.widget(dateTimeViewFinder), isA<TestableFormField<DateTime>>(),
        reason: "O widget com a key 'evaluation-datetime-field' deveria ser um TestableFormField<DateTime>");
    TestableFormField<DateTime> dateTimeFormField = tester.widget(
        dateTimeViewFinder);

    final Finder commentViewFinder = find.byKey(
        Key('evaluation-comment-field'));
    expect(commentViewFinder, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-comment-field'");
    expect(tester.widget(commentViewFinder), isA<TestableFormField<String>>(),
        reason: "O widget com a key 'evaluation-comment-field' deveria ser um TestableFormField<String>");
    TestableFormField<String> commentFormField = tester.widget(
        commentViewFinder);

    final aHourAgo = DateTime.now().subtract(Duration(hours: 1));
    hospitalSelectionFormField.setValue(FakeHttpSnsDataSource().hospitals[0]);
    //ratingFormField.setValue(4);
    dateTimeFormField.setValue(aHourAgo);
    commentFormField.setValue("No comments");


    final Finder submitButtonViewFinder = find.byKey(
        Key('evaluation-form-submit-button'));
    expect(submitButtonViewFinder, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-form-submit-button'");
    await tester.tap(submitButtonViewFinder);
    await tester.pumpAndSettle();

    // it should show a text near the field explaining the error
    expect(find.textContaining('Preencha a avaliação'), findsOneWidget);

    // it should show a snackbar telling a field is missing
    expect(find.byType(SnackBar), findsOneWidget);



    final Finder submitButtonViewFinder2 = find.byKey(
        Key('evaluation-form-submit-button'));
    expect(submitButtonViewFinder2, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-form-submit-button'");
    await tester.tap(submitButtonViewFinder2);
    await tester.pumpAndSettle();
  }
  );

  testWidgets('avaliacao sem hospital', (WidgetTester tester) async {
    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider<HttpSnsDataSource>.value(value: FakeHttpSnsDataSource()),
        Provider<SqfliteSnsDataSource>.value(value: FakeSqfliteSnsDataSource()),
        Provider<LocationModule>.value(value: FakeLocationModule()),
        Provider<ConnectivityModule>.value(value: FakeConnectivityModule()),
      ],
      child: const MyApp(),
    ));


    // have to wait for async initializations
    await tester.pumpAndSettle(Duration(milliseconds: 200));

    var avaliacoesBottomBarItemFinder = find.byKey(
        Key('avaliacoes-bottom-bar-item'));
    expect(avaliacoesBottomBarItemFinder, findsOneWidget,
        reason: "Deveria existir um NavigationDestination com a key 'avaliacoes-bottom-bar-item'");
    await tester.tap(avaliacoesBottomBarItemFinder);
    await tester.pumpAndSettle();

    final Finder hospitalSelectionViewFinder = find.byKey(Key('evaluation-hospital-selection-field'));
    expect(hospitalSelectionViewFinder, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-hospital-selection-field'");
    expect(tester.widget(hospitalSelectionViewFinder), isA<TestableFormField<Hospital>>(),
        reason: "O widget com a key 'evaluation-hospital-selection-field' deveria ser um TestableFormField<Hospital>");


    final Finder ratingViewFinder = find.byKey(Key('evaluation-rating-field'));
    expect(ratingViewFinder, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-rating-field'");
    expect(tester.widget(ratingViewFinder), isA<TestableFormField<int>>(),
        reason: "O widget com a key 'evaluation-rating-field' deveria ser um TestableFormField<int>");
    TestableFormField<int> ratingFormField = tester.widget(ratingViewFinder);

    final Finder dateTimeViewFinder = find.byKey(
        Key('evaluation-datetime-field'));
    expect(dateTimeViewFinder, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-datetime-field'");
    expect(
        tester.widget(dateTimeViewFinder), isA<TestableFormField<DateTime>>(),
        reason: "O widget com a key 'evaluation-datetime-field' deveria ser um TestableFormField<DateTime>");
    TestableFormField<DateTime> dateTimeFormField = tester.widget(
        dateTimeViewFinder);

    final Finder commentViewFinder = find.byKey(
        Key('evaluation-comment-field'));
    expect(commentViewFinder, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-comment-field'");
    expect(tester.widget(commentViewFinder), isA<TestableFormField<String>>(),
        reason: "O widget com a key 'evaluation-comment-field' deveria ser um TestableFormField<String>");
    TestableFormField<String> commentFormField = tester.widget(
        commentViewFinder);

    final aHourAgo = DateTime.now().subtract(Duration(hours: 1));
    //hospitalSelectionFormField.setValue(FakeHttpSnsDataSource().hospitals[0]);
    ratingFormField.setValue(4);
    dateTimeFormField.setValue(aHourAgo);
    commentFormField.setValue("No comments");


    final Finder submitButtonViewFinder = find.byKey(
        Key('evaluation-form-submit-button'));
    expect(submitButtonViewFinder, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-form-submit-button'");
    await tester.tap(submitButtonViewFinder);
    await tester.pumpAndSettle();

    // it should show a text near the field explaining the error
    expect(find.textContaining('Seleciona um hospital'), findsOneWidget);

    // it should show a snackbar telling a field is missing
    expect(find.byType(SnackBar), findsOneWidget);



    final Finder submitButtonViewFinder2 = find.byKey(
        Key('evaluation-form-submit-button'));
    expect(submitButtonViewFinder2, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-form-submit-button'");
    await tester.tap(submitButtonViewFinder2);
    await tester.pumpAndSettle();
  }
  );





  testWidgets('Pesquisa de hospitais na searchBar', (WidgetTester tester) async {
    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider<HttpSnsDataSource>.value(value: FakeHttpSnsDataSource()),
        Provider<SqfliteSnsDataSource>.value(value: FakeSqfliteSnsDataSource()),
        Provider<LocationModule>.value(value: FakeLocationModule()),
        Provider<ConnectivityModule>.value(value: FakeConnectivityModule()),
      ],
      child: const MyApp(),
    ));


    await tester.pumpAndSettle(Duration(milliseconds: 200));


    var listBottomBarItemFinder = find.byKey(Key('lista-bottom-bar-item'));
    expect(listBottomBarItemFinder, findsOneWidget,
        reason: "Deveria existir um NavigationDestination com a key 'lista-bottom-bar-item'");
    await tester.tap(listBottomBarItemFinder);
    await tester.pump();    // one pump for circular progress indicator
    await tester.pump(Duration(milliseconds: 100));  // another pump should still show circular progress indicator


    final searchFieldFinder = find.byKey(Key('search-hospital-field'));
    await tester.enterText(searchFieldFinder, 'hospital 1');
    await tester.pumpAndSettle();


    final Finder listViewFinder = find.byKey(Key('list-view'));
    expect(listViewFinder, findsOneWidget);
   // final Finder listTilesFinder = find.descendant(
     //   of: listViewFinder, matching: find.byType(ListTile));
    // final tiles = List.from(tester.widgetList<ListTile>(listTilesFinder));



    expect(find.text('hospital 1'), findsAtLeastNWidgets(1),
        reason: "Deveria existir pelo menos um Text com o texto 'hospital 1' (primeiro elemento da lista)");
  });




  testWidgets('Hospital com Urgência e Mais Próximo no dashboard', (WidgetTester tester) async {

    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider<HttpSnsDataSource>.value(value: FakeHttpSnsDataSource()),
        Provider<SqfliteSnsDataSource>.value(value: FakeSqfliteSnsDataSource()),
        Provider<LocationModule>.value(value: FakeLocationModule(latitude: 38.7580, longitude: -9.1531)),
        Provider<ConnectivityModule>.value(value: FakeConnectivityModule()),
      ],
      child: const MyApp(),
    ));

    await tester.pumpAndSettle(Duration(milliseconds: 200));


    var listBottomBarItemFinder = find.byKey(Key('dashboard-bottom-bar-item'));
    expect(listBottomBarItemFinder, findsOneWidget);
    await tester.tap(listBottomBarItemFinder);
    await tester.pumpAndSettle();



    final finder = find.descendant(
        of: find.byKey(Key('ContainerUrgenciaProximo')),
        matching: find.text('🏥 hospital 1'));

    expect(finder, findsOneWidget);

  });



  testWidgets('Hospital melhor Classificado no dashboard', (WidgetTester tester) async {

    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider<HttpSnsDataSource>.value(value: FakeHttpSnsDataSource()),
        Provider<SqfliteSnsDataSource>.value(value: FakeSqfliteSnsDataSource()),
        Provider<LocationModule>.value(value: FakeLocationModule()),
        Provider<ConnectivityModule>.value(value: FakeConnectivityModule()),
      ],
      child: const MyApp(),
    ));



    await tester.pumpAndSettle(Duration(milliseconds: 200));

    var avaliacoesBottomBarItemFinder = find.byKey(
        Key('avaliacoes-bottom-bar-item'));
    expect(avaliacoesBottomBarItemFinder, findsOneWidget,
        reason: "Deveria existir um NavigationDestination com a key 'avaliacoes-bottom-bar-item'");
    await tester.tap(avaliacoesBottomBarItemFinder);
    await tester.pumpAndSettle();

    final Finder hospitalSelectionViewFinder = find.byKey(Key('evaluation-hospital-selection-field'));
    expect(hospitalSelectionViewFinder, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-hospital-selection-field'");
    expect(tester.widget(hospitalSelectionViewFinder), isA<TestableFormField<Hospital>>(),
        reason: "O widget com a key 'evaluation-hospital-selection-field' deveria ser um TestableFormField<Hospital>");
    TestableFormField<Hospital> hospitalSelectionFormField = tester.widget(hospitalSelectionViewFinder);

    final Finder ratingViewFinder = find.byKey(Key('evaluation-rating-field'));
    expect(ratingViewFinder, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-rating-field'");
    expect(tester.widget(ratingViewFinder), isA<TestableFormField<int>>(),
        reason: "O widget com a key 'evaluation-rating-field' deveria ser um TestableFormField<int>");
    TestableFormField<int> ratingFormField = tester.widget(ratingViewFinder);

    final Finder dateTimeViewFinder = find.byKey(Key('evaluation-datetime-field'));
    expect(dateTimeViewFinder, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-datetime-field'");
    expect(tester.widget(dateTimeViewFinder), isA<TestableFormField<DateTime>>(),
        reason: "O widget com a key 'evaluation-datetime-field' deveria ser um TestableFormField<DateTime>");
    TestableFormField<DateTime> dateTimeFormField = tester.widget(dateTimeViewFinder);

    final Finder commentViewFinder = find.byKey(Key('evaluation-comment-field'));
    expect(commentViewFinder, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-comment-field'");
    expect(tester.widget(commentViewFinder), isA<TestableFormField<String>>(),
        reason: "O widget com a key 'evaluation-comment-field' deveria ser um TestableFormField<String>");
    TestableFormField<String> commentFormField = tester.widget(commentViewFinder);


    final aHourAgo = DateTime.now().subtract(Duration(hours: 1));
    hospitalSelectionFormField.setValue(FakeHttpSnsDataSource().hospitals[0]);
    ratingFormField.setValue(5);
    dateTimeFormField.setValue(aHourAgo);
    commentFormField.setValue("No comments");

    final Finder submitButtonViewFinder = find.byKey(Key('evaluation-form-submit-button'));
    expect(submitButtonViewFinder, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-form-submit-button'");
    await tester.tap(submitButtonViewFinder);
    await tester.pumpAndSettle();



    expect(find.byType(SnackBar), findsOneWidget);



    final Finder submitButtonViewFinder2 = find.byKey(Key('evaluation-form-submit-button'));
    expect(submitButtonViewFinder2, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-form-submit-button'");
    await tester.ensureVisible(submitButtonViewFinder2);
    await tester.tap(submitButtonViewFinder2);
    await tester.pumpAndSettle();

    var listBottomBarItemFinder = find.byKey(Key('dashboard-bottom-bar-item'));
    expect(listBottomBarItemFinder, findsOneWidget);
    await tester.tap(listBottomBarItemFinder);
    await tester.pumpAndSettle();

    final finder = find.descendant(
        of: find.byKey(Key('ContainerClassificado')),
        matching: find.text('🏥 hospital 1'));

    expect(finder, findsOneWidget);

  });


  testWidgets('Hospital melhor Classificado no dashboard', (WidgetTester tester) async {

    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider<HttpSnsDataSource>.value(value: FakeHttpSnsDataSource()),
        Provider<SqfliteSnsDataSource>.value(value: FakeSqfliteSnsDataSource()),
        Provider<LocationModule>.value(value: FakeLocationModule()),
        Provider<ConnectivityModule>.value(value: FakeConnectivityModule()),
      ],
      child: const MyApp(),
    ));



    await tester.pumpAndSettle(Duration(milliseconds: 200));

    var avaliacoesBottomBarItemFinder = find.byKey(
        Key('avaliacoes-bottom-bar-item'));
    expect(avaliacoesBottomBarItemFinder, findsOneWidget,
        reason: "Deveria existir um NavigationDestination com a key 'avaliacoes-bottom-bar-item'");
    await tester.tap(avaliacoesBottomBarItemFinder);
    await tester.pumpAndSettle();

    final Finder hospitalSelectionViewFinder = find.byKey(Key('evaluation-hospital-selection-field'));
    expect(hospitalSelectionViewFinder, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-hospital-selection-field'");
    expect(tester.widget(hospitalSelectionViewFinder), isA<TestableFormField<Hospital>>(),
        reason: "O widget com a key 'evaluation-hospital-selection-field' deveria ser um TestableFormField<Hospital>");
    TestableFormField<Hospital> hospitalSelectionFormField = tester.widget(hospitalSelectionViewFinder);

    final Finder ratingViewFinder = find.byKey(Key('evaluation-rating-field'));
    expect(ratingViewFinder, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-rating-field'");
    expect(tester.widget(ratingViewFinder), isA<TestableFormField<int>>(),
        reason: "O widget com a key 'evaluation-rating-field' deveria ser um TestableFormField<int>");
    TestableFormField<int> ratingFormField = tester.widget(ratingViewFinder);

    final Finder dateTimeViewFinder = find.byKey(Key('evaluation-datetime-field'));
    expect(dateTimeViewFinder, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-datetime-field'");
    expect(tester.widget(dateTimeViewFinder), isA<TestableFormField<DateTime>>(),
        reason: "O widget com a key 'evaluation-datetime-field' deveria ser um TestableFormField<DateTime>");
    TestableFormField<DateTime> dateTimeFormField = tester.widget(dateTimeViewFinder);

    final Finder commentViewFinder = find.byKey(Key('evaluation-comment-field'));
    expect(commentViewFinder, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-comment-field'");
    expect(tester.widget(commentViewFinder), isA<TestableFormField<String>>(),
        reason: "O widget com a key 'evaluation-comment-field' deveria ser um TestableFormField<String>");
    TestableFormField<String> commentFormField = tester.widget(commentViewFinder);


    final aHourAgo = DateTime.now().subtract(Duration(hours: 1));
    hospitalSelectionFormField.setValue(FakeHttpSnsDataSource().hospitals[0]);
    ratingFormField.setValue(5);
    dateTimeFormField.setValue(aHourAgo);
    commentFormField.setValue("No comments");

    final Finder submitButtonViewFinder = find.byKey(Key('evaluation-form-submit-button'));
    expect(submitButtonViewFinder, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-form-submit-button'");
    await tester.tap(submitButtonViewFinder);
    await tester.pumpAndSettle();



    expect(find.byType(SnackBar), findsOneWidget);



    final Finder submitButtonViewFinder2 = find.byKey(Key('evaluation-form-submit-button'));
    expect(submitButtonViewFinder2, findsOneWidget,
        reason: "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-form-submit-button'");
    await tester.ensureVisible(submitButtonViewFinder2);
    await tester.tap(submitButtonViewFinder2);
    await tester.pumpAndSettle();

    var listBottomBarItemFinder = find.byKey(Key('dashboard-bottom-bar-item'));
    expect(listBottomBarItemFinder, findsOneWidget);
    await tester.tap(listBottomBarItemFinder);
    await tester.pumpAndSettle();

    final finder = find.descendant(
        of: find.byKey(Key('ContainerClassificado')),
        matching: find.text('🏥 hospital 1'));

    expect(finder, findsOneWidget);

  });

  testWidgets('Avalia dois e Hospital Melhor Classificado no dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider<HttpSnsDataSource>.value(value: FakeHttpSnsDataSource()),
        Provider<SqfliteSnsDataSource>.value(value: FakeSqfliteSnsDataSource()),
        Provider<LocationModule>.value(value: FakeLocationModule()),
        Provider<ConnectivityModule>.value(value: FakeConnectivityModule()),
      ],
      child: const MyApp(),
    ));

    await tester.pumpAndSettle(Duration(milliseconds: 200));


    var avaliacoesBottomBarItemFinder = find.byKey(Key('avaliacoes-bottom-bar-item'));
    await tester.tap(avaliacoesBottomBarItemFinder);
    await tester.pumpAndSettle();


    final hospitalSelectionViewFinder = find.byKey(Key('evaluation-hospital-selection-field'));
    final ratingViewFinder = find.byKey(Key('evaluation-rating-field'));
    final dateTimeViewFinder = find.byKey(Key('evaluation-datetime-field'));
    final commentViewFinder = find.byKey(Key('evaluation-comment-field'));
    final submitButtonViewFinder = find.byKey(Key('evaluation-form-submit-button'));

    TestableFormField<Hospital> hospitalSelectionFormField = tester.widget(hospitalSelectionViewFinder);
    TestableFormField<int> ratingFormField = tester.widget(ratingViewFinder);
    TestableFormField<DateTime> dateTimeFormField = tester.widget(dateTimeViewFinder);
    TestableFormField<String> commentFormField = tester.widget(commentViewFinder);

    final aHourAgo = DateTime.now().subtract(Duration(hours: 1));

    hospitalSelectionFormField.setValue(FakeHttpSnsDataSource().hospitals[0]);
    ratingFormField.setValue(5);
    dateTimeFormField.setValue(aHourAgo);
    commentFormField.setValue("No comments");

    await tester.tap(submitButtonViewFinder);
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);


    //

    final hospitalSelectionViewFinder2 = find.byKey(Key('evaluation-hospital-selection-field'));
    final ratingViewFinder2 = find.byKey(Key('evaluation-rating-field'));
    final dateTimeViewFinder2 = find.byKey(Key('evaluation-datetime-field'));
    final commentViewFinder2 = find.byKey(Key('evaluation-comment-field'));
    final submitButtonViewFinder2 = find.byKey(Key('evaluation-form-submit-button'));

    TestableFormField<Hospital> hospitalSelectionFormField2 = tester.widget(hospitalSelectionViewFinder2);
    TestableFormField<int> ratingFormField2 = tester.widget(ratingViewFinder2);
    TestableFormField<DateTime> dateTimeFormField2 = tester.widget(dateTimeViewFinder2);
    TestableFormField<String> commentFormField2 = tester.widget(commentViewFinder2);

    final aHourAgo2 = DateTime.now().subtract(Duration(hours: 1));

    hospitalSelectionFormField2.setValue(FakeHttpSnsDataSource().hospitals[1]);
    ratingFormField2.setValue(5);
    dateTimeFormField2.setValue(aHourAgo2);
    commentFormField2.setValue("No comments");

    await tester.tap(submitButtonViewFinder2);
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);


    var listBottomBarItemFinder = find.byKey(Key('dashboard-bottom-bar-item'));
    await tester.tap(listBottomBarItemFinder);
    await tester.pumpAndSettle();

    final finder = find.descendant(
        of: find.byKey(Key('ContainerClassificado')),
        matching: find.text('🏥 hospital 1'));

    expect(finder, findsOneWidget);

  });



  testWidgets('Pesquisa de hospitais filtro Urgência', (WidgetTester tester) async {

    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider<HttpSnsDataSource>.value(value: FakeHttpSnsDataSource()),
        Provider<SqfliteSnsDataSource>.value(value: FakeSqfliteSnsDataSource()),
        Provider<LocationModule>.value(value: FakeLocationModule()),
        Provider<ConnectivityModule>.value(value: FakeConnectivityModule()),
      ],
      child: const MyApp(),
    ));


    await tester.pumpAndSettle(Duration(milliseconds: 200));

    var listBottomBarItemFinder = find.byKey(Key('lista-bottom-bar-item'));
    expect(listBottomBarItemFinder, findsOneWidget,
        reason: "Deveria existir um NavigationDestination com a key 'lista-bottom-bar-item'");
    await tester.tap(listBottomBarItemFinder);
    await tester.pumpAndSettle();



    final Finder filtroFinder = find.byKey(Key('filtro'));

    await tester.tap(filtroFinder);
    await tester.pumpAndSettle();


    expect(find.text('hospital 1'), findsOneWidget);

    expect(find.text('hospital 2'), findsNothing);
  });





}

