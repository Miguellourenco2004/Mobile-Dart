import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:provider/provider.dart';

import '../connectivity_module.dart';
import '../data/http_sns_datasource.dart';
import '../data/sns_repository.dart';
import '../data/sqflite_sns_datasource.dart';
import '../location_module.dart';
import '../models/hospital.dart';
import 'descricao_screen.dart';

class Maps extends StatefulWidget {
  @override
  State<Maps> createState() => _MapsState();
}
class _MapsState extends State<Maps> {
  late SnsRepository snsRepository;

  late Future<LatLng> _currentPFuture;
  late Future<List<Hospital>> _futureHospitais;
  GoogleMapController? mapController;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final httpSnsDataSource = Provider.of<HttpSnsDataSource>(context);
    final connectivityModule = Provider.of<ConnectivityModule>(context);
    final sqfliteSnsDataSource = Provider.of<SqfliteSnsDataSource>(context);
    final location = Provider.of<LocationModule>(context);

    snsRepository = SnsRepository(
      connectivityModule,
      sqfliteSnsDataSource,
      httpSnsDataSource,
      location,
    );

    _futureHospitais = snsRepository.getAllHospitals();
    _currentPFuture = snsRepository.obterLocalizacaoInicial();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<Hospital>>(
        future: _futureHospitais,
        builder: (context, hospitaisSnapshot) {
          if (hospitaisSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (hospitaisSnapshot.hasError) {
            return Center(child: Text('Erro: ${hospitaisSnapshot.error}'));
          }

          if (!hospitaisSnapshot.hasData || hospitaisSnapshot.data!.isEmpty) {
            return const Center(child: Text('Nenhum hospital encontrado.'));
          }

          return FutureBuilder<LatLng>(
            future: _currentPFuture,
            builder: (context, localizacaoSnapshot) {
              if (localizacaoSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (localizacaoSnapshot.hasError) {
                return Center(child: Text('Erro ao obter localização: ${localizacaoSnapshot.error}'));
              }

              final posicaoAtual = localizacaoSnapshot.data!;
              final hospitais = hospitaisSnapshot.data!;

              final markersHospitais = hospitais
                  .where((hospital) => hospital.latitude != null && hospital.longitude != null)
                  .map((hospital) => Marker(
                markerId: MarkerId('${hospital.latitude},${hospital.longitude}'),
                position: LatLng(hospital.latitude!, hospital.longitude!),
                icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DescricaoScreen(hospital: hospital),
                    ),
                  );
                },
              ))
                  .toSet();

              return GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: posicaoAtual,
                  zoom: 14,
                ),
                myLocationEnabled: true,
                myLocationButtonEnabled: true,
                markers: markersHospitais,
                onMapCreated: (controller) => mapController = controller,
              );
            },
          );
        },
      ),
    );
  }
}
