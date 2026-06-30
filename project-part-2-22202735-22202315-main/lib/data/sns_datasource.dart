import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:prjectcm/models/evaluation_report.dart';
import '../models/hospital.dart';
import '../models/waiting_time.dart';

abstract class SnsDataSource {

  Future<void> insertHospital(Hospital hospital);

  Future<List<Hospital>> getAllHospitals();

  Future<List<Hospital>> getHospitalsByName(String name);

  Future<Hospital> getHospitalDetailById(int hospitalId);

  Future<void> attachEvaluation(int hospitalId, EvaluationReport report);

  Future<List<WaitingTime>> getHospitalWaitingTimes(int hospitalId);

  Future<void> deleteAll() ;

  Future<void>deleteAvaliation();

  Future<List<EvaluationReport>> getEvaluationReport(Hospital hospitalId);

  Future<double> media(int hospitalId);

  Future<bool> existeHospitais();


  Future<Hospital?> melhorClassificado();




  List<Hospital> listarHospitais();


  Future<bool> checkConexao();

  List<Hospital> listarHospitaisUrgencia();

  List<Hospital> listarHospitaisNome(String palavra);

  void avalicao(EvaluationReport avalicao, Hospital hospital2);


  double media2(Hospital hospital);

  Future<double?> distanciaHospital(Hospital hospital);

  Future<Hospital?> urgenciaProximo();

  Future<LatLng> obterLocalizacaoInicial();

  String limparnome(String nome);

  Future<List<Hospital>> maisProximos(int numeroHospitais);



  String tratarTexto(String texto);

  Future<void> insertWaitingTime(int hospitalId, dynamic waitingTime);



}
