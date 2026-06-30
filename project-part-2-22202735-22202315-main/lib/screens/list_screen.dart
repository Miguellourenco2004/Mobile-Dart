import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prjectcm/data/http_sns_datasource.dart';
import 'package:prjectcm/screens/descricao_screen.dart';
import 'package:prjectcm/screens/screens.dart';
import 'package:provider/provider.dart';
import '../connectivity_module.dart';
import '../data/sns_repository.dart';
import '../data/sqflite_sns_datasource.dart';
import '../location_module.dart';
import '../models/hospital.dart';
import '../widgets/search_bar.dart';

class ListScreen extends StatefulWidget {
  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  late SnsRepository snsRepository;
  List<Hospital> listaHospitais = [];
  bool filtro = false;
  late Future<List<Hospital>> _fetchFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final httpSnsDataSource = Provider.of<HttpSnsDataSource>(context);
    final connectivityModule = Provider.of<ConnectivityModule>(context);
    final sqfliteSnsDataSource = Provider.of<SqfliteSnsDataSource>(context);
    final location = Provider.of<LocationModule>(context);

    snsRepository = SnsRepository(
        connectivityModule, sqfliteSnsDataSource, httpSnsDataSource, location);
    if (listaHospitais.isEmpty) {
      _fetchFuture = snsRepository.getAllHospitals().then((hospitais) {
        listaHospitais = hospitais;
        return hospitais;
      });
    }
  }

  void atualizarListaHospitais(String query) {
    setState(() {
      listaHospitais = snsRepository.listarHospitaisNome(query);
    });
  }

  String temEmergencia(bool? temEmergencia) {
    if (temEmergencia == true) {
      return "🚨 Com urgência";
    } else {
      return "🔒 Urgência encerrada";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 80,
        title: Text(pages[1].title),
        backgroundColor: const Color(0xFF00a79E),
      ),
      body: Center(
        child: Column(
          children: [
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
              child: Row(
                children: [
                  Expanded(
                    child:
                        SearchBarWidget(onTextChanged: atualizarListaHospitais, key : Key('search-hospital-field')),
                  ),
                  GestureDetector(
                    key: const Key('filtro'),
                    onTap: () {
                      setState(() {
                        if (filtro == true) {
                          listaHospitais = snsRepository.listarHospitais();
                          filtro = false;
                        } else {
                          listaHospitais =
                              snsRepository.listarHospitaisUrgencia();
                          filtro = true;
                        }
                      });
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text("🚨", style: TextStyle(fontSize: 28)),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder<List<dynamic>>(
                future: Future.wait([
                  _fetchFuture,
                  snsRepository.checkConexao(),
                  snsRepository.existeHospitais()
                ]),
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return const Center(
                        child: Text('Erro ao carregar hospitais.'));
                  } else {
                    final conectado = snapshot.data![1] as bool;
                    final existeHospitais = snapshot.data![2] as bool;

                    return Column(
                      children: [
                        if (conectado == false && existeHospitais == false)
                          Expanded(
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Text(
                                  "Não foi possível obter os hospitais. Verifique a conectividade e volte a tentar",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 18),
                                ),
                              ),
                            ),
                          ),
                        if (conectado || (conectado == false && listaHospitais.isNotEmpty))
                          Expanded(
                              child: ListView.builder(
                            key: const Key('list-view'),
                            itemCount: listaHospitais.length,
                            itemBuilder: (context, index) {
                              final hospital = listaHospitais[index];
                              return Card(
                                color: Colors.white,
                                margin: const EdgeInsets.symmetric(
                                    vertical: 12.0, horizontal: 10.0),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16.0),
                                ),
                                elevation: 4,
                                child: Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: ListTile(
                                    key: ValueKey(hospital.id),
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => DescricaoScreen(
                                            hospital: hospital,
                                          ),
                                        ),
                                      );
                                    },
                                    title: Text(
                                      snsRepository.limparnome(hospital.name),
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF00a79E),
                                      ),
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const SizedBox(height: 4),
                                        Text(
                                          "📍${hospital.district ?? 'Morada não disponível'}",
                                          style: GoogleFonts.fredoka(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          temEmergencia(hospital.hasEmergency),
                                          style: GoogleFonts.fredoka(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: hospital.hasEmergency!
                                                ? Colors.red
                                                : Colors.yellow,
                                          ),
                                        ),
                                      ],
                                    ),
                                    trailing: const Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          '🔍 Ver detalhes',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.blueAccent,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          )),
                      ],
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
