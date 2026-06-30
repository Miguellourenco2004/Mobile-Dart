import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:path/path.dart';
import 'package:prjectcm/data/sns_datasource.dart';
import 'package:prjectcm/models/evaluation_report.dart';
import 'package:prjectcm/models/hospital.dart';
import 'package:prjectcm/models/waiting_time.dart';
import 'package:sqflite/sqflite.dart';

class SqfliteSnsDataSource extends SnsDataSource {
  Database? _database;

  Future<void> init() async {
    _database = await openDatabase(
      join(await getDatabasesPath(), 'hospitals.db'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE hospital (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            latitude REAL,
            longitude REAL,
            address TEXT,
            phoneNumber INTEGER,
            email TEXT,
            district TEXT,
            hasEmergency INTEGER,
            mediaAvaliacao REAL
          )
        ''');

        await db.execute('''
          CREATE TABLE evaluation_report (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            hospitalId INTEGER,
            notas TEXT,
            avaliacao INTEGER,
            data DATETIME,
            FOREIGN KEY(hospitalId) REFERENCES hospital(id)
          )
        ''');

        await db.execute('''
  CREATE TABLE waiting_time (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    hospitalId INTEGER,
    lastUpdate TEXT,
    description TEXT,
    FOREIGN KEY(hospitalId) REFERENCES hospital(id)
  )
''');

        await db.execute('''
  CREATE TABLE triagem_nivel (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    waitingTimeId INTEGER, 
    color TEXT,
    people INTEGER,
    time INTEGER,
    FOREIGN KEY(waitingTimeId) REFERENCES waiting_time(id)
  )
''');
      },
      version: 1,
    );
  }


  @override
  Future<void> attachEvaluation(int hospitalId, EvaluationReport report) async {


    final id = await _database!.insert(
      'evaluation_report',
      {
        'hospitalId': hospitalId,
        'notas': report.notas ?? '',
        'avaliacao': report.avaliacao,
        'data': report.data.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    print(" Avaliação inserida com ID $id para hospital ID $hospitalId");
    final result = await _database!.query('evaluation_report');
    print(" Todos os relatórios de avaliação: $result");
  }


  @override
  Future<void> deleteAll() async {

    if(_database!=null) {
      print("Teste aqui");


      await _database!.transaction((txn) async {
        await txn.delete('triagem_nivel');
        await txn.delete('waiting_time');
        //await txn.delete('evaluation_report');
        await txn.delete('hospital');
      });
    }
  }

  Future<void> deleteWaitingTimes() async {

    await _database!.transaction((txn) async {
      await txn.delete('triagem_nivel');
      await txn.delete('waiting_time');
    });

  }

  @override
  Future<bool> existeHospitais() async {
    if(_database != null) {
      final List result = await _database!.rawQuery("SELECT * FROM hospital");
      print(result.length);
      if (result.isEmpty) {
        return false;
      } else {
        return true;
      }
    }else{
      return false;
    }
  }



  @override
  Future<List<Hospital>> getAllHospitals() async {
    final List result = await _database!.rawQuery("SELECT * FROM hospital");

    return result.map((entry) => Hospital.fromDB(entry)).toList();
  }


  @override
  Future<Hospital> getHospitalDetailById(int hospitalId) async {


    final List result = await _database!.rawQuery(
        "SELECT * FROM hospital where id= ?", [hospitalId]);

    if (result.isEmpty) {
      throw extension("nao existe esse id ");
    }
    return Hospital.fromDB(result.first);

    // TODO: implement getHospitalDetailById

  }

  @override
  Future<List<WaitingTime>> getHospitalWaitingTimes(int hospitalId) async {




    List<WaitingTime> temposDeEspera = [];

    final List waitingTimes = await _database!.rawQuery("SELECT * FROM waiting_time where hospitalId = ?", [hospitalId]);

    for(var row in waitingTimes){

      final waitingTime = WaitingTime.fromDB(row);

      final List triagemResults = await _database!.rawQuery(
          "SELECT * FROM triagem_nivel where waitingTimeId = ?", [row['id']]
      );

      waitingTime.temposDeEspera = triagemResults.map((nivel) => TriagemNivel.fromDB(nivel)).toList();


      temposDeEspera.add(waitingTime);

    }

    return temposDeEspera;
  }

  @override
  Future<List<Hospital>> getHospitalsByName(String name) async {

    final List result = await _database!.rawQuery(
        "SELECT * FROM hospital where name= ?", [name]);

    if (result.isEmpty) {
      throw extension("nao existe esse id ");
    }

    List<Hospital> ola = [];

    for (int i = 0; i < result.length; i++) {
      ola.add(Hospital.fromDB(result[i]));
    }


    return ola;




  }

  @override
  Future<void> insertHospital(Hospital hospital) async {

    final List<Map<String, dynamic>> existing = await _database!.query(
      'hospital',
      where: 'id = ?',
      whereArgs: [hospital.id],
    );

    if (existing.isEmpty) {

      await _database!.insert('hospital', hospital.toDb());
    } else {
      print('Hospital com id ${hospital.id} já existe. Ignorado.');
    }
  }




// devem apenas implementar aqui só e apenas os métodos da classe abstrata



  Future<void> deletAll() async {


    await _database!.transaction((txn) async {
      await txn.delete('triagem_nivel');
      await txn.delete('waiting_time');
      await txn.delete('evaluation_report');
      await txn.delete('hospital');
    });
  }

  @override
  Future<List<EvaluationReport>> getEvaluationReport(Hospital hospitalId) async {


    List<Map<String, dynamic>> result = await _database!.rawQuery(
      "SELECT * FROM evaluation_report WHERE hospitalId = ?",
      [hospitalId.id],
    );

    final results = await _database!.query('evaluation_report');
    print(" Todos os relatórios de avaliação: $results");
    if (result.isEmpty) {
      throw Exception(
          "Não existe avaliação para o hospital com ID $hospitalId");
    }

    return result.map((entry) => EvaluationReport.fromDB(entry)).toList();
  }


  @override
  Future<void> deleteAvaliation() {
    // TODO: implement deleteAvaliation
    throw UnimplementedError();
  }
  @override
  Future<Hospital> melhorClassificado() async {

    final List<Map<String, dynamic>> result = await _database!.rawQuery(
      'SELECT * FROM hospitais ORDER BY avaliacao DESC LIMIT 1',
    );

    if (result.isNotEmpty) {

      return Hospital.fromMap(result.first);
    } else {
      throw Exception('Nenhum hospital encontrado.');
    }
  }


  @override
  Future<double> media(int hospitalId) async {
    if (_database ==null){
      Exception("deu");
    }

    final List<Map<String, dynamic>> result = await _database!.rawQuery(
      "SELECT avaliacao FROM evaluation_report WHERE hospitalId = ?",
      [hospitalId],
    );


    if (result.isEmpty) {
      return 0.0;
    }

    double soma = 0.0;

    for (var row in result) {
      soma += (row['avaliacao'] as num).toDouble();
    }

    double media = soma / result.length;


    await _database!.rawUpdate(
      "UPDATE hospital SET mediaAvaliacao = ? WHERE id = ?",
      [media, hospitalId],
    );

    return media;
  }


  @override
  Future<Hospital?> urgenciaProximo() {
    throw Exception('Not available');
  }

  @override
  double media2(Hospital hospital) {
    throw Exception('Not available');
  }

  @override
  List<Hospital> listarHospitaisUrgencia() {
    throw Exception('Not available');
  }

  @override
  List<Hospital> listarHospitaisNome(String palavra) {
    throw Exception('Not available');
  }

  @override
  List<Hospital> listarHospitais() {
    throw Exception('Not available');
  }

  @override
  Future<double?> distanciaHospital(Hospital hospital) {
    throw Exception('Not available');
  }

  @override
  Future<bool> checkConexao() {
    // TODO: implement checkConexao
    throw Exception('Not available');
  }


  @override
  void avalicao(EvaluationReport avalicao, Hospital hospital2) {
    // TODO: implement avalicao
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
  Future<void> insertWaitingTime( int hospitalId, dynamic  waitingTime) async {
    if (_database == null) {
      throw Exception("Database não inicializada");
    }

    final data = waitingTime.toDb();
    data['hospitalId'] = hospitalId;
    await _database!.insert('waiting_time', data);
  }

  Future<int> obterWaitingTime(int hospitalId) async {
    if (_database == null) {
      throw Exception("Database não inicializada");
    }


    List<Map<String, dynamic>> result = await _database!.rawQuery(
      "SELECT * FROM waiting_time WHERE hospitalId = ?",
      [hospitalId],
    );



    final results = await _database!.query('waiting_time');
    print(" Todos os relatórios de avaliação: $results");
    if (result.isEmpty) {
      throw Exception(
          "Não existe waitingTimes para o hospital com ID $hospitalId");
    }


    return result.first['id'] as int;

  }

  Future<void> insertTriagemNiveis(List<TriagemNivel> niveis,
      waitingTimeId) async {
    if (_database == null) {
      throw Exception("Database não inicializada");
    }

    for (var nivel in niveis) {
      final data = nivel.toDb();
      data['waitingTimeId'] = waitingTimeId;
      await _database!.insert('triagem_nivel', data);
    }
  }
}