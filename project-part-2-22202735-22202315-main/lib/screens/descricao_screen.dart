import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:prjectcm/models/evaluation_report.dart';
import 'package:prjectcm/models/hospital.dart';
import 'package:prjectcm/models/waiting_time.dart';
import 'package:provider/provider.dart';
import '../connectivity_module.dart';
import '../data/http_sns_datasource.dart';
import '../data/sns_repository.dart';
import '../data/sqflite_sns_datasource.dart';
import '../location_module.dart';

class DescricaoScreen extends StatefulWidget {
  final Hospital hospital;

  const DescricaoScreen({super.key, required this.hospital});

  @override
  State<DescricaoScreen> createState() => _DescricaoscreenState();
}

class _DescricaoscreenState extends State<DescricaoScreen> {
  late Hospital hospital;
  late SnsRepository snsRepository;
  late Future<List<WaitingTime>> hospitalTemposDeEspera;
  late Future<List<EvaluationReport>> avaliacoes;
  late Future<double> media;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final httpSnsDataSource = Provider.of<HttpSnsDataSource>(context);
    final connectivityModule = Provider.of<ConnectivityModule>(context);
    final sqfliteSnsDataSource = Provider.of<SqfliteSnsDataSource>(context);
    final location = Provider.of<LocationModule>(context);
    snsRepository = SnsRepository(connectivityModule, sqfliteSnsDataSource, httpSnsDataSource, location);
    hospital = widget.hospital;

    hospitalTemposDeEspera = snsRepository.getHospitalWaitingTimes(hospital.id!);
    avaliacoes = snsRepository.getEvaluationReport(hospital);
    media = snsRepository.media(hospital.id!);
  }

  String temEmergencia(bool? temEmergencia) {
    return temEmergencia == true ? "Com urgência" : "Sem Urgência";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 80,
        title: const Text("Descrição Hospital"),
        backgroundColor: const Color(0xFF00a79E),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                shape: const RoundedRectangleBorder(),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListTile(
                        leading: const Icon(Icons.local_hospital_outlined,
                            color: Color(0xFF00a79E)),
                        title: Text(hospital.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 18)),
                      ),
                      ListTile(
                        leading: const Icon(Icons.place,
                            color: Color(0xFF00a79E)),
                        title: Text(
                            hospital.district ?? 'Distrito não disponível',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 18)),
                        subtitle: FutureBuilder<double?>(
                          future: snsRepository.distanciaHospital(hospital),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Text('Calculando distância...');
                            } else if (snapshot.hasError ||
                                snapshot.data == null) {
                              return Text(
                                  '${hospital.address ?? 'Morada não disponível'}');
                            } else {
                              final distancia = snapshot.data!;
                              return Text(
                                  '${hospital.address ?? ''} - ${distancia.toInt()} metros');
                            }
                          },
                        ),
                      ),
                      ListTile(
                        leading: const Icon(Icons.phone_android,
                            color: Color(0xFF00a79E)),
                        title: Text(
                            hospital.phoneNumber?.toString() ??
                                'Telefone não disponível',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 18)),
                      ),
                      ListTile(
                        leading: const Icon(Icons.email_outlined,
                            color: Color(0xFF00a79E)),
                        title: Text(hospital.email ?? 'Email não disponível',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 18)),
                      ),
                      ListTile(
                        leading: const Icon(Icons.emergency_outlined,
                            color: Color(0xFF00a79E)),
                        title: Text(temEmergencia(hospital.hasEmergency),
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 18)),
                      ),
                      const SizedBox(height: 10),
                      FutureBuilder<double>(
                        future: media,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Text(
                              'Calculando média...',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            );
                          } else if (snapshot.hasError) {
                            return const Text(
                              'Erro ao calcular média',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            );
                          } else {
                            final media = snapshot.data ?? 0.0;
                            return Text(
                              media == 0.0
                                  ? 'Média de avaliações: Indisponível'
                                  : 'Média de avaliações: ${media.toStringAsFixed(1)}',
                              key: const Key('hospital-average-rating'),
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              FutureBuilder(
                future: hospitalTemposDeEspera,
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                        child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(
                        child: Text('Erro: ${snapshot.error}'));
                  } else if (!snapshot.hasData ||
                      snapshot.data!.isEmpty) {
                    return const Center(
                        child: Text('Sem Tempos de Espera disponiveis.'));
                  }

                  hospital.temposEspera = snapshot.data!;

                  return Container(

                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: hospital.temposEspera
                          .map((waitingTime) => Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(
                            waitingTime.description ?? "",
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF00a79E)),

                          ),
                          const SizedBox(height: 4),
                          Table(
                            border: TableBorder.all(
                                color: Colors.black),
                            children: [
                              const TableRow(
                                  decoration: BoxDecoration(
                                    color: Color(0xFF00a79E), // Azul/verde claro

                                  ),
                                  children: [
                                Padding(
                                  padding:
                                  EdgeInsets.all(4.0),
                                  child: Text('Cor',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontWeight:
                                          FontWeight.bold)),
                                ),
                                Padding(
                                  padding:
                                  EdgeInsets.all(4.0),
                                  child: Text('Tempo',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontWeight:
                                          FontWeight.bold)),
                                ),
                                Padding(
                                  padding:
                                  EdgeInsets.all(4.0),
                                  child: Text('Pessoas',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontWeight:
                                          FontWeight.bold)),
                                ),
                              ]),
                              ...?waitingTime.temposDeEspera
                                  ?.map((triagem) =>
                                  TableRow(children: [
                                    Padding(
                                      padding:
                                      const EdgeInsets
                                          .all(4.0),
                                      child: Text(
                                          triagem.color!),
                                    ),
                                    Padding(
                                      padding:
                                      const EdgeInsets
                                          .all(4.0),
                                      child: Text(
                                          '${triagem.time} min'),
                                    ),
                                    Padding(
                                      padding:
                                      const EdgeInsets
                                          .all(4.0),
                                      child: Text(
                                          '${triagem.people}'),
                                    ),
                                  ]))
                            ],
                          ),
                          const SizedBox(height: 16),
                        ],
                      ))
                          .toList(),
                    ),
                  );
                },
              ),
              const Text(
                "Avaliações",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              FutureBuilder<List<EvaluationReport>>(
                future: avaliacoes,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return const Center(child: Text("DEU ERRO"));
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text("Sem avaliações"));
                  }

                  final avaliacoes = snapshot.data!;

                  return ListView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      ...avaliacoes.map((avaliacao) => Card(
                        margin: const EdgeInsets.symmetric(
                            vertical: 8, horizontal: 12),
                        shape: const RoundedRectangleBorder(),
                        child: ListTile(
                          title: Text(
                            DateFormat('dd/MM/yyyy HH:mm')
                                .format(avaliacao.data),
                            style: const TextStyle(
                                fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                  'Avaliação: ${avaliacao.avaliacao.toString()}'),
                              const Text('Notas:'),
                              Text(avaliacao.notas?.isNotEmpty == true
                                  ? avaliacao.notas!
                                  : 'Nota não disponível'),
                            ],
                          ),
                        ),
                      )),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
