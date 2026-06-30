import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prjectcm/data/sns_repository.dart';

import '../connectivity_module.dart';
import '../data/http_sns_datasource.dart';
import '../data/sqflite_sns_datasource.dart';
import '../location_module.dart';
import '../models/hospital.dart';
import 'descricao_screen.dart';

class DashBoard extends StatefulWidget {
  @override
  State<DashBoard> createState() => _DashBoardState();
}

class _DashBoardState extends State<DashBoard> {
  late SnsRepository snsRepository;
  List<Hospital> listaHospitais = [];
  late Future<List<Hospital>> fetchFuture;
  late Future<List<Hospital>> hospitaisMaisProximos;
  late Future<Hospital?> urgencia;
  late Future<Hospital?> hospitalmelhorclassificado;

  final List<String> frases = [
    "🩺 A saúde começa com a prevenção.",
    "🚑 Em caso de urgência, age rápido.",
    "💊 Cuida do corpo, cuida da mente.",
    "🏥 Confia no SNS, estamos contigo.",
    "👨‍⚕️ Um check-up pode salvar vidas.",
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final httpSnsDataSource = Provider.of<HttpSnsDataSource>(context);
    final connectivityModule = Provider.of<ConnectivityModule>(context);
    final sqfliteSnsDataSource = Provider.of<SqfliteSnsDataSource>(context);
    final location = Provider.of<LocationModule>(context);

    snsRepository = SnsRepository(
        connectivityModule, sqfliteSnsDataSource, httpSnsDataSource, location);
    hospitaisMaisProximos = snsRepository.maisProximos(2);

    urgencia = snsRepository.urgenciaProximo();
    hospitalmelhorclassificado = snsRepository.melhorClassificado();

    if (listaHospitais.isEmpty) {
      fetchFuture = snsRepository.getAllHospitals().then((hospitais) {
        listaHospitais = hospitais;
        return hospitais;
      });
    }
  }

  String temEmergencia(bool? temEmergencia) {
    if (temEmergencia == true) {
      return "🚨 Com urgência";
    } else {
      return "🔒 Sem urgência";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          color: Color(0xFFFAFAFA),
          child: Column(children: [
            Container(
              height: 180,
              padding: const EdgeInsets.only(left: 20, right: 20),
              width: MediaQuery.of(context).size.width,
              decoration: BoxDecoration(
                color: Color(0xFF00a79E),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 30),
                        Text(
                          "Olá!",
                          style: GoogleFonts.fredoka(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text("Encontra aqui o teu hospital",
                            style: GoogleFonts.fredoka(
                              fontSize: 24,
                              color: Colors.white,
                            )),
                      ],
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: Image.asset(
                      'lib/assets/image_doctor.png',
                      height: 200,
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 25),
            Text(
              "📍 Hospitais mais próximos de ti!",
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            FutureBuilder<List<Hospital>>(
              future: hospitaisMaisProximos,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError || snapshot.data == null) {
                  return Text('Erro ao carregar os hospitais.');
                } else {
                  final hospitais = snapshot.data!;
                  return SizedBox(
                    height: 415,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      itemCount: hospitais.length,
                      itemBuilder: (context, index) {
                        final hospital = hospitais[index];
                        return Card(
                          color: Colors.white,
                          margin: const EdgeInsets.symmetric(vertical: 8.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.0),
                          ),
                          elevation: 4,
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(16.0),
                            title: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "🏥 ${snsRepository.limparnome(hospital.name)}",
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF00a79E),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "📍${hospital.district ?? 'Morada não disponível'}",
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: hospital.hasEmergency!
                                              ? Color(0xFFFFEBEE)
                                              : Color(0xFFFFF8E1),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          temEmergencia(hospital.hasEmergency),
                                          style: GoogleFonts.fredoka(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: hospital.hasEmergency!
                                                ? Colors.red
                                                : Colors.yellow[800],
                                          ),
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      FutureBuilder<double?>(
                                        future: snsRepository
                                            .distanciaHospital(hospital),
                                        builder: (context, snapshot) {
                                          if (!snapshot.hasData) {
                                            return Text("📏 ...",
                                                style: TextStyle(fontSize: 18));
                                          } else {
                                            return Text(
                                              "📏 ${snapshot.data!.toInt()}metros",
                                              style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.black,
                                              ),
                                            );
                                          }
                                        },
                                      ),
                                      SizedBox(height: 35),
                                      GestureDetector(
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  DescricaoScreen(
                                                      hospital: hospital),
                                            ),
                                          );
                                        },
                                        child: Text(
                                          "🔍 Ver detalhes",
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.blue,
                                          ),
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                }
              },
            ),
            SizedBox(height: 25),
            SizedBox(
              height: 140,
              child: PageView(
                controller: PageController(viewportFraction: 0.85),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Color(0xFF00A79E),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Center(
                        child: Text(
                          frases[0],
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Color(0xFF00A79E),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Center(
                        child: Text(
                          frases[1],
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Color(0xFF00A79E),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Center(
                        child: Text(
                          frases[2],
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Color(0xFF00A79E),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Center(
                        child: Text(
                          frases[3],
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 35),
            Text(
              "⭐ Hospital melhor avaliado!",
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            FutureBuilder<Hospital?>(
              future: hospitalmelhorclassificado,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return CircularProgressIndicator();
                } else if (snapshot.hasError || snapshot.data == null) {
                  return Text('Nenhum hospital com urgência encontrado.');
                } else {
                  final hospital = snapshot.data!;
                  return Container(
                    key: Key('ContainerClassificado'),
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: SizedBox(
                      child: Card(
                        color: Colors.white,
                        margin: const EdgeInsets.symmetric(vertical: 8.0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16.0),
                        ),
                        elevation: 4,
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16.0),
                          title: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "🏥 ${snsRepository.limparnome(hospital.name)}",
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF00a79E),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      "📍${hospital.district ?? 'Morada não disponível'}",
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: hospital.hasEmergency!
                                            ? Color(0xFFFFEBEE)
                                            : Color(0xFFFFF8E1),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        temEmergencia(hospital.hasEmergency),
                                        style: GoogleFonts.fredoka(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: hospital.hasEmergency!
                                              ? Colors.red
                                              : Colors.yellow[800],
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    FutureBuilder<double?>(
                                      future: snsRepository
                                          .distanciaHospital(hospital),
                                      builder: (context, snapshot) {
                                        if (!snapshot.hasData) {
                                          return Text("📏 ...",
                                              style: TextStyle(fontSize: 18));
                                        } else {
                                          return Text(
                                            "📏 ${snapshot.data!.toInt()} metros",
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.black,
                                            ),
                                          );
                                        }
                                      },
                                    ),
                                    SizedBox(height: 35),
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                DescricaoScreen(
                                                    hospital: hospital),
                                          ),
                                        );
                                      },
                                      child: Text(
                                        "🔍 Ver detalhes",
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.blue,
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }
              },
            ),
            SizedBox(height: 35),
            Text(
              "🚨 Urgência mais próxima disponível!",
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            FutureBuilder<Hospital?>(
              future: urgencia,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return CircularProgressIndicator();
                } else if (snapshot.hasError || snapshot.data == null) {
                  return Text('Nenhum hospital com urgência encontrado.');
                } else {
                  ;
                  final hospital = snapshot.data!;

                  return Container(
                    key: Key('ContainerUrgenciaProximo'),
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: SizedBox(
                      child: Card(
                        color: Colors.white,
                        margin: const EdgeInsets.symmetric(vertical: 8.0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16.0),
                        ),
                        elevation: 4,
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16.0),
                          title: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "🏥 ${snsRepository.limparnome(hospital.name)}",
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF00a79E),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      "📍${hospital.district ?? 'Morada não disponível'}",
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: hospital.hasEmergency!
                                            ? Color(0xFFFFEBEE)
                                            : Color(0xFFFFF8E1),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        temEmergencia(hospital.hasEmergency),
                                        style: GoogleFonts.fredoka(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: hospital.hasEmergency!
                                              ? Colors.red
                                              : Colors.yellow[800],
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    FutureBuilder<double?>(
                                      future: snsRepository
                                          .distanciaHospital(hospital),
                                      builder: (context, snapshot) {
                                        if (!snapshot.hasData) {
                                          return Text("📏 ...",
                                              style: TextStyle(fontSize: 18));
                                        } else {
                                          return Text(
                                            "📏 ${snapshot.data!.toInt()} metros",
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.black,
                                            ),
                                          );
                                        }
                                      },
                                    ),
                                    SizedBox(height: 35),
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                DescricaoScreen(
                                                    hospital: hospital),
                                          ),
                                        );
                                      },
                                      child: Text(
                                        "🔍 Ver detalhes",
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.blue,
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }
              },
            ),
            SizedBox(height: 35),
            Container(
              height: 200,
              width: MediaQuery.of(context).size.width,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: Color(0xFF00A79E),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Contactos de Emergência Nacionais:",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Divider(color: Colors.white70, thickness: 1),
                  SizedBox(height: 12),
                  Text("🚒 LBP (Bombeiros): +351 421 380",
                      style: TextStyle(color: Colors.white, fontSize: 16)),
                  SizedBox(height: 8),
                  Text("👮‍♂️ PSP (Polícia): +218 111 000",
                      style: TextStyle(color: Colors.white, fontSize: 16)),
                  SizedBox(height: 8),
                  Text("📞 Número de Emergência Nacional: 112",
                      style: TextStyle(color: Colors.white, fontSize: 16)),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
