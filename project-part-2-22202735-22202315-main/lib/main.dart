
import 'package:flutter/material.dart';
import 'dart:io' as io;
import 'package:prjectcm/location_module.dart';
import 'package:prjectcm/main_screen.dart';
import 'package:prjectcm/theme.dart';
import 'package:provider/provider.dart';

import 'GPSLocationModule.dart';
import 'connectivity_module.dart';
import 'data/http_sns_datasource.dart';

import 'data/sqflite_sns_datasource.dart';

import 'RealConnectivityModule.dart';


class _HttpOverrides extends io.HttpOverrides {
  @override
  io.HttpClient createHttpClient(io.SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (io.X509Certificate cert, String host, int port) => true;
  }
}

void main() {
  io.HttpOverrides.global = _HttpOverrides();

  runApp(
    MultiProvider(
      providers: [
        Provider<HttpSnsDataSource>.value(value: HttpSnsDataSource()),
        Provider<ConnectivityModule>.value(value: Conecctivity()),
        Provider<SqfliteSnsDataSource>.value(value: SqfliteSnsDataSource()),
        Provider<LocationModule>.value(value: LocationService())
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {



    final database = context.read<SqfliteSnsDataSource>();


    return FutureBuilder(
      future: database.init(),
      builder: (_, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          return MaterialApp(
            title: 'Hospitais',
            theme: themeLight(),
            home: const MainPage(),
          );
        } else {
          return const MaterialApp(
            home: Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
          );
        }
      },
    );
  }
}
