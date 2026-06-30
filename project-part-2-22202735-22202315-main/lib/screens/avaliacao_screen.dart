import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:testable_form_field/testable_form_field.dart';


import 'package:prjectcm/models/hospital.dart';
import '../connectivity_module.dart';
import '../data/http_sns_datasource.dart';
import '../data/sns_repository.dart';
import 'package:prjectcm/screens/screens.dart';

import '../data/sqflite_sns_datasource.dart';
import '../location_module.dart';
import '../models/evaluation_report.dart';

class AvaliacaoScreen extends StatefulWidget {
  @override
  State<AvaliacaoScreen> createState() => _AvaliacaoScreenState();
}

class _AvaliacaoScreenState extends State<AvaliacaoScreen> {
  final _formKey = GlobalKey<FormState>();
  Hospital? _selectedHospital;
  String? _notas;
  int? _avaliacao;
  late DateTime _dataSelecionada;
  late SnsRepository snsRepository;
  late TextEditingController _dataController;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final  httpSnsDataSource = Provider.of<HttpSnsDataSource>(context);
    final  connectivityModule = Provider.of<ConnectivityModule>(context);
    final  sqfliteSnsDataSource = Provider.of<SqfliteSnsDataSource>(context);
    final location = Provider.of<LocationModule>(context);
    snsRepository = SnsRepository(connectivityModule, sqfliteSnsDataSource, httpSnsDataSource,location);
    _dataSelecionada = DateTime.now();
    _dataController = TextEditingController();

  }

  void _submit() {
    final isValid = _formKey.currentState!.validate();
    if (isValid) {
      _formKey.currentState!.save();

      final avaliacao = EvaluationReport(
        notas: _notas,
        avaliacao: _avaliacao!,
        data: _dataSelecionada,
      );



      snsRepository.avalicao(avaliacao, _selectedHospital!);
      snsRepository.attachEvaluation(_selectedHospital!.id!, avaliacao);

      setState(() {
        _selectedHospital = null;
        _dataSelecionada = DateTime.now();
        _notas = null;
        _avaliacao = null;
        _formKey.currentState!.reset();
        _dataController.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Enviado com sucesso!",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: Colors.green,
        ),
      );

    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, preencha todos os campos obrigatórios.'),
        ),
      );
    }

  }



  @override
  Widget build(BuildContext context) {


    return FutureBuilder<List<Hospital>>(
      future: snsRepository.getAllHospitals(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Erro ao carregar hospitais'));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(child: Text('Nenhum hospital encontrado'));
        }

        final hospitais = snapshot.data!;

        return Scaffold(
          backgroundColor: const Color(0xFFFAFAFA),
          appBar: AppBar(
            title: Text(pages[3].title),
            backgroundColor: const Color(0xFF00a79E),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                children: [

                  buildHospitalDropdownField(hospitais),
                  const SizedBox(height: 11),
                  buildDataehoraField(),
                  const SizedBox(height: 11),
                  buildAvaliacaoTotalField(),
                  const SizedBox(height: 11),
                  buildNotasField(),
                  const SizedBox(height: 15),
                  ElevatedButton(
                    key: const Key('evaluation-form-submit-button'),
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00a79E),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      minimumSize: const Size(200, 60),
                    ),
                    child: const Text(
                      'Submeter',
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }


  TestableFormField<Hospital> buildHospitalDropdownField(List<Hospital> hospitais) {
    return TestableFormField<Hospital>(
      key: Key('evaluation-hospital-selection-field'),
      getValue: () => _selectedHospital!,
      internalSetValue: (state, value) {
        _selectedHospital = value;
        //_selectedHospitalId = value.id;
        state.didChange(value);
      },
      validator: (value) {
        if (value == null) {
          return 'Seleciona um hospital';
        }
        return null;
      },
      onSaved: (value) {
        _selectedHospital = value!;

      },
      builder: (field) {
        return DropdownButtonFormField<int>(
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
          value: _selectedHospital?.id,
          decoration: InputDecoration(
            labelText: 'Nome do Hospital',
            labelStyle: TextStyle(
              fontWeight: FontWeight.bold,
            ),
            helperText: field.errorText == null ? ' ' : null,
            filled: true,
            fillColor: Colors.grey[100],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            errorText: field.errorText,
          ),
          items: hospitais.map((hospital) {
            return DropdownMenuItem<int>(
              value: hospital.id,
              child: SizedBox(
                width: 300,
                child: Text(
                  hospital.name ,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            );
          }).toList(),
          onChanged: (selectedId) {
            final selectedHospital = hospitais.firstWhere(
                  (hospital) => hospital.id == selectedId,
              orElse: () => hospitais.first,
            );
            _selectedHospital = selectedHospital;

            field.didChange(selectedHospital);
          },
        );
      },
    );
  }


  FormField<DateTime> buildDataehoraField() {
    return TestableFormField<DateTime>(
      key: Key('evaluation-datetime-field'),
      getValue: () => _dataSelecionada,
      internalSetValue: (state, value) {
        _dataSelecionada = value;
        _dataController.text = DateFormat('dd/MM/yyyy HH:mm').format(value);
        state.didChange(value);
      },
      validator: (value) {
        if (value == null) {
          return 'Por favor insira a data e hora';
        }
        return null;
      },
      onSaved: (value) {
        _dataSelecionada = value!;
      },
      builder: (field) {
        return GestureDetector(
          onTap: () async {
            final DateTime? pickedDate = await showDatePicker(
              context: context,
              initialDate: _dataSelecionada,
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );

            if (pickedDate != null) {
              final TimeOfDay? pickedTime = await showTimePicker(
                context: context,
                initialTime: TimeOfDay.fromDateTime(_dataSelecionada),
              );

              if (pickedTime != null) {
                final DateTime fullDateTime = DateTime(
                  pickedDate.year,
                  pickedDate.month,
                  pickedDate.day,
                  pickedTime.hour,
                  pickedTime.minute,
                );

                _dataSelecionada = fullDateTime;
                _dataController.text =
                    DateFormat('dd/MM/yyyy HH:mm').format(fullDateTime);
                field.didChange(fullDateTime);
              }
            }
          },
          child: AbsorbPointer(
            child: TextField(
              controller: _dataController,
              decoration: InputDecoration(
                labelText: 'Data e hora',
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                errorText: field.errorText,
                helperText: field.errorText == null ? ' ' : null,
              ),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        );
      },
    );
  }


  FormField<String> buildNotasField() {
    return TestableFormField<String>(
      key: Key('evaluation-comment-field'),
      getValue: () => _notas!,
      internalSetValue: (state, value) {
        _notas = value;
        state.didChange(value);
      },
      onSaved: (value) {
        _notas = value ?? '';
      },
      builder: (field) {
        return TextField(
          style:  const TextStyle(fontWeight: FontWeight.bold),
          keyboardType: TextInputType.multiline,
          maxLines: 10,
          minLines: 2,

          decoration: InputDecoration(
            labelStyle: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
            labelText: 'Escreva notas aqui...',
            filled: true,
            fillColor: Colors.grey[100],

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),

              borderSide: BorderSide.none,
            ),

            errorText: field.errorText,
          ),
          onChanged: (value) {
            field.didChange(value);
          },
        );
      },
    );
  }

  FormField<int> buildAvaliacaoTotalField() {
    return TestableFormField<int>(
      key: const Key('evaluation-rating-field'),
      getValue: () => _avaliacao!,
      internalSetValue: (state, value) {
        _avaliacao = value;
        state.didChange(value);
      },
      onSaved: (value) {
        _avaliacao = value!;
      },
      validator: (value) {
        if (value == null || value == 0) {
          return 'Preencha a avaliação';
        }
        return null;
      },
      builder: (field) {
        return Column(

          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Text('Avaliação do Hospital',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),),

            const SizedBox(height: 8),
            Row(
              children: List.generate(5, (index) {
                final estrelaIndex = index + 1;
                return IconButton(
                  icon: Icon(
                    field.value != null && field.value! >= estrelaIndex
                        ? Icons.star
                        : Icons.star_border,
                    color: Color(0xFF00a79E),
                  ),
                  onPressed: () {
                    field.didChange(estrelaIndex);
                  },
                );
              }),
            ),

            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text(
                field.errorText ?? ' ', // sempre mostra algo
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

}
