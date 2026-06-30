import 'dart:convert';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:prjectcm/data/sns_datasource.dart';
import 'package:prjectcm/models/evaluation_report.dart';
import 'package:prjectcm/models/hospital.dart';
import 'package:prjectcm/models/waiting_time.dart';
import 'package:prjectcm/http/http_client.dart';



class HttpSnsDataSource extends SnsDataSource {

  HttpClient _client = HttpClient();


  @override
  Future<void> attachEvaluation(int hospitalId, EvaluationReport report) {
    // TODO: implement attachEvaluation
    throw UnimplementedError();
  }

  @override
  Future<List<Hospital>> getAllHospitals() async {
    final response = await _client.get(
      url: 'https://servicos.min-saude.pt/pds/api/tems/institution',
    );

    if (response.statusCode == 200) {
      final responseJSON = jsonDecode(response.body);
      List charactersJSON = responseJSON['Result'];

      List<Hospital> hospitais = [];

      for (Map map in charactersJSON) {
        int hospitalId = map['Id'];


        bool jaExiste = hospitais.any((h) => h.id == hospitalId);
        if (jaExiste) continue;

        print(map['Name']);

        Hospital hospital = Hospital(
          id: map['Id'],
          name: map['Name'],
          latitude: map['Latitude'],
          longitude: map['Longitude'],
          address: map['Address'],
          phoneNumber: map['Phone'],
          email: map['Email'],
          district: map['District'],
          hasEmergency: map['HasEmergency'],
        );

        hospitais.add(hospital);
      }

      return hospitais;
    } else {
      throw Exception('status code: ${response.statusCode}');
    }
  }



  @override
  Future<Hospital> getHospitalDetailById(int hospitalId) async {
    var hospitais = await getAllHospitals();

    for (var hospital in hospitais) {
      if (hospital.id == hospitalId) {
        return hospital;
      }
    }

    throw Exception('Hospital com ID $hospitalId não encontrado');
  }

  @override
  Future<List<WaitingTime>> getHospitalWaitingTimes(int hospitalId) async {
    final response = await _client.get(
        url: 'https://servicos.min-saude.pt/pds/api/tems/standbyTime/$hospitalId');

    if (response.statusCode == 200) {
      final responseJSON = jsonDecode(response.body);
      List charactersJSON = responseJSON['Result'];

      List<WaitingTime> waitingTimes = charactersJSON.map((characterJSON) =>
          WaitingTime.fromMap(characterJSON)).toList();


      return waitingTimes;
    } else {
      return [];
    }
  }


  @override
  Future<List<Hospital>> getHospitalsByName(String name) async {
    var hospitais = await getAllHospitals();
    List<Hospital> resultado = [];

    for (var i in hospitais) {
      if (i.name.toLowerCase().contains(name.toLowerCase())) {
        resultado.add(i);
      }
    }

    return resultado;
  }


  @override
  Future<void> insertHospital(Hospital hospital) {
    // TODO: implement insertHospital
    throw UnimplementedError();
  }

  @override
  Future<void> deleteAll() {
    throw Exception('Not available');
  }


  @override
  Future<List<EvaluationReport>> getEvaluationReport(Hospital hospitalId) {
    throw Exception('Not available');
  }


  @override
  Future<void> deleteAvaliation() {
    throw Exception('Not available');
  }

  @override
  Future<bool> existeHospitais() {
    throw Exception('Not available');
  }


  @override
  Future<Hospital> melhorClassificado() {
    throw Exception('Not available');
  }

  @override
  Future<double> media(int hospitalId) {
    throw Exception('Not available');
  }

  @override
  void avalicao(EvaluationReport avalicao, Hospital hospital2) {
    throw Exception('Not available');
  }

  @override
  Future<bool> checkConexao() {
    throw Exception('Not available');
  }

  @override
  Future<double?> distanciaHospital(Hospital hospital) async {
    throw Exception('Not available');
  }

  @override
  List<Hospital> listarHospitais() {
    throw Exception('Not available');
  }

  @override
  List<Hospital> listarHospitaisNome(String palavra) {
    throw Exception('Not available');
  }

  @override
  List<Hospital> listarHospitaisUrgencia() {
    throw Exception('Not available');
  }

  @override
  double media2(Hospital hospital) {
    throw Exception('Not available');
  }


  @override
  Future<Hospital?> urgenciaProximo() {
    throw Exception('Not available');
  }

  @override
  Future<LatLng> obterLocalizacaoInicial() {
    throw Exception('Not available');
  }

  @override
  String limparnome(String nome) {
    throw Exception('Not available');
  }

  @override
  Future<List<Hospital>> maisProximos(int numeroHospitais) {
    throw Exception('Not available');
  }

  @override
  String tratarTexto(String texto) {
    throw Exception('Not available');
  }


  @override
  Future<void> insertWaitingTime(int hospitalId, dynamic waitingTime){
    throw Exception('Not available');
  }

}