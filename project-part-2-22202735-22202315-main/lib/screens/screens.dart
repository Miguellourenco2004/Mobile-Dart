import 'package:flutter/material.dart';
import 'package:prjectcm/screens/maps_screen.dart';
import 'package:prjectcm/screens/list_screen.dart';
import 'avaliacao_screen.dart';
import 'dashboard_screen.dart';

final pages = [
  (title : 'Dashboard',icon : Icons.dashboard ,wiget: DashBoard(), key: Key('dashboard-bottom-bar-item')),
  (title : 'Lista de Hospitais',icon : Icons.list ,wiget: ListScreen(),  key: Key('lista-bottom-bar-item')),
  (title : 'Mapas',icon : Icons.map ,wiget: Maps(), key: Key('mapa-bottom-bar-item')),
  (title : 'Avaliação',icon : Icons.star ,wiget: AvaliacaoScreen(),  key: Key('avaliacoes-bottom-bar-item')),
];