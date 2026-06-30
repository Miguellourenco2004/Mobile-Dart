import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import 'package:prjectcm/connectivity_module.dart';
import 'package:prjectcm/data/http_sns_datasource.dart';
import 'package:prjectcm/data/sns_datasource.dart';
import 'package:prjectcm/data/sqflite_sns_datasource.dart';
import 'package:prjectcm/models/hospital.dart';
import 'package:prjectcm/models/waiting_time.dart';
import '../location_module.dart';
import '../models/evaluation_report.dart';


class SnsRepository extends SnsDataSource {
  SqfliteSnsDataSource local;
  HttpSnsDataSource remote;
  ConnectivityModule conecctivityService;
  List<Hospital> listaHospitais = [];
  List<WaitingTime> temposEspera = [];
  LocationModule   locationService;


  SnsRepository(this.conecctivityService, this.local, this.remote, this.locationService);


@override
  List<Hospital> listarHospitais() {
  print("Sem Urgencia");
    return listaHospitais;
  }

  @override
  Future<bool> existeHospitais() async {
    return await local.existeHospitais();
  }

  @override
  Future<bool> checkConexao() async {
    return  await conecctivityService.checkConnectivity();
  }


  @override
  List<Hospital> listarHospitaisUrgencia() {
    print("Urgencia");
    List<Hospital> listaHospitaisUrgencia = [];

    for (final hospital in listaHospitais) {
      if (hospital.hasEmergency == true) {
        listaHospitaisUrgencia.add(hospital);
      }
    }

    return listaHospitaisUrgencia;
  }

  @override
  String tratarTexto(String texto) {
    return texto
        .toLowerCase()
        .replaceAll(RegExp(r'[\u0300-\u036f]'), '')
        .replaceAll(RegExp(r'[^\w\s]+'), '');
  }


  @override
  List<Hospital> listarHospitaisNome(String palavra) {
    List<Hospital> listaHospitaisPalavra = [];
    String palavraMinuscula = tratarTexto(palavra);

    for (final hospital in listaHospitais) {
      List<String> nomeHospitalTratado = [];

      List<String> nomeHospitalSeparado = hospital.name.split(" ");

      for (final nomeHospital in nomeHospitalSeparado) {
        String nomeTratado = tratarTexto(nomeHospital);
        nomeHospitalTratado.add(nomeTratado);
      }

      for (final hospitalNome in nomeHospitalTratado) {
        if (hospitalNome.startsWith(palavraMinuscula) || hospitalNome.endsWith(palavraMinuscula) ) {
          listaHospitaisPalavra.add(hospital);
          break;
        }
      }
    }

    return listaHospitaisPalavra;
  }

  @override
  void avalicao(EvaluationReport avalicao, Hospital hospital2) {
    hospital2.reports.add(avalicao);
    hospital2.mediaAvaliacao = media2(hospital2);
  }

  @override
  double media2(Hospital hospital) {
    double soma = 0.0;
    int contador = 0;
    double media = 0.0;

    if (hospital.reports.isNotEmpty) {
      for (var ho in hospital.reports) {
        soma += ho.avaliacao;
        contador++;
      }
      if (contador > 0) {
        media = soma / contador;
      }
    }

    return media;
  }






  @override
  Future<List<Hospital>> maisProximos(int numeroHospitais) async {
    bool conectado = await conecctivityService.checkConnectivity();


    LocationData currentPosition = await locationService.onLocationChanged().first;

    if (conectado) {



      List<Hospital> listaHospitais = await remote.getAllHospitals();

      listaHospitais.sort((a, b) {
        double distanciaA = Geolocator.distanceBetween(
          currentPosition.latitude!,
          currentPosition.longitude!,
          a.latitude!,
          a.longitude!,
        );

        double distanciaB = Geolocator.distanceBetween(
          currentPosition.latitude!,
          currentPosition.longitude!,
          b.latitude!,
          b.longitude!,
        );

        return distanciaA.compareTo(distanciaB);
      });

      return listaHospitais.take(numeroHospitais).toList();
    } else {


      List<Hospital> listaHospitais = await local.getAllHospitals();

      listaHospitais.sort((a, b) {
        double distanciaA = Geolocator.distanceBetween(
          currentPosition.latitude!,
          currentPosition.longitude!,
          a.latitude!,
          a.longitude!,
        );

        double distanciaB = Geolocator.distanceBetween(
          currentPosition.latitude!,
          currentPosition.longitude!,
          b.latitude!,
          b.longitude!,
        );

        return distanciaA.compareTo(distanciaB);
      });

      return listaHospitais.take(numeroHospitais).toList();
    }
  }




  @override
  Future<double?> distanciaHospital(Hospital hospital) async {



    LocationData localAtual = await locationService.onLocationChanged().first;

    return Geolocator.distanceBetween(
      localAtual.latitude!,
      localAtual.longitude!,
      hospital.latitude!,
      hospital.longitude!,
    ) ;


  }


    @override
  Future<LatLng> obterLocalizacaoInicial() async {
    try {
      final locationData = await locationService.onLocationChanged().first.timeout(
        const Duration(seconds: 2),
      );

      return LatLng(locationData.latitude!, locationData.longitude!);
    } catch (_) {

      return const LatLng(38.7636, -9.0931);
    }
  }


  Future<Hospital?> melhorClassificado() async {
    bool conectado = await conecctivityService.checkConnectivity();

    List<Hospital> listaHospitais = conectado
        ? await remote.getAllHospitals()
        : await local.getAllHospitals();

    Hospital? hospitalMelhorClassificado;
    double melhorNota = -1;

    try {
      for (var hospital in listaHospitais) {
        double medias = await media(hospital.id!);

        if (medias > melhorNota) {
          melhorNota = medias;
          hospitalMelhorClassificado = hospital;
        }
      }
    } catch (e) {
      for (var hospital in listaHospitais) {
        double medias = media2(hospital);

        if (medias > melhorNota) {
          melhorNota = medias;
          hospitalMelhorClassificado = hospital;
        }
      }
    }

    return hospitalMelhorClassificado;
  }






  @override
  Future<Hospital?> urgenciaProximo() async {
    bool conectado = await conecctivityService.checkConnectivity();
    LocationData currentPosition = await locationService.onLocationChanged().first;



    List<Hospital> listaHospitais = conectado
        ? await remote.getAllHospitals()
        : await local.getAllHospitals();



    Hospital? hospitalMaisProximo;
    double menorDistancia = double.infinity;

    for (var hospital in listaHospitais) {
      if (hospital.hasEmergency == true) {
        double distancia = Geolocator.distanceBetween(
          currentPosition.latitude!,
              currentPosition.longitude!,
          hospital.latitude!,
          hospital.longitude!,
        );

        if (distancia < menorDistancia) {
          menorDistancia = distancia;
          hospitalMaisProximo = hospital;
        }
      }
    }

    return hospitalMaisProximo;
  }



  @override
  Future<void> attachEvaluation(int hospitalId, EvaluationReport report) async {

    local.attachEvaluation(hospitalId, report);
  }


  @override
  Future<List<Hospital>> getAllHospitals() async {
    bool conectado = await conecctivityService.checkConnectivity();
    if (conectado) {
      listaHospitais = await remote.getAllHospitals();
      await local.deleteAll().then((_) {
        for (var host in listaHospitais) {
          local.insertHospital(host);
        }
      });
      return listaHospitais;
    } else {
      listaHospitais = await local.getAllHospitals();
      return listaHospitais;
    }
  }


  @override
  Future<Hospital> getHospitalDetailById(int hospitalId) async {

    bool conectado = await conecctivityService.checkConnectivity();

    if (conectado){
      return remote.getHospitalDetailById(hospitalId);
    }
    return local.getHospitalDetailById(hospitalId);
  }

  @override
  Future<List<WaitingTime>> getHospitalWaitingTimes(int hospitalId) async {
    bool conectado = await conecctivityService.checkConnectivity();

    if (conectado) {
      temposEspera = await remote.getHospitalWaitingTimes(hospitalId);

      await local.deleteWaitingTimes();

      for (var host in temposEspera) {

        await local.insertWaitingTime(hospitalId, host);

        final waitingTimeId = await local.obterWaitingTime(hospitalId);
        await local.insertTriagemNiveis(host.temposDeEspera!, waitingTimeId);
      }

      return temposEspera;
    } else {
      temposEspera = await local.getHospitalWaitingTimes(hospitalId);
      return temposEspera;
    }
  }


  @override
  Future<List<Hospital>> getHospitalsByName(String name) async{
    bool conectado = await conecctivityService.checkConnectivity();

    if (conectado){

      return remote.getHospitalsByName(name);
    }

    return local.getHospitalsByName(name);




  }

  @override
  Future<void> insertHospital(Hospital hospital) async {
    local.insertHospital(hospital);
  }


  @override
  Future<void> deleteAll() async {
    local.deletAll();
  }



  @override
  Future<List<EvaluationReport>> getEvaluationReport(Hospital hospitalId) async {
    List<EvaluationReport> loca;

    try {

      print("passou aqui 1  ");

      loca =  await local.getEvaluationReport(hospitalId);

    } catch (e) {

      print("passou aqui  2 ");
      loca = hospitalId.reports;
    }

    return loca;
  }


  @override
  Future<void> deleteAvaliation() async {
    local.deleteAvaliation();
  }

  @override
  Future<double> media(int hospitalId) {
    return local.media(hospitalId);
  }



  @override
  String limparnome(String nome) {
    final indice = nome.indexOf('(');  // se nao achar retorna -1
    if (indice != -1) {
      return nome.substring(0, indice).trim();
    }
    return nome.trim(); // Se não houver '(', retorna a string completa limpa
  }


  Future<void> insertWaitingTime(int hospitalId, dynamic waitingTime){
    throw Exception('Not available');
  }

}

