class EvaluationReport {
  String? notas;
  int avaliacao;
  DateTime data;


  EvaluationReport({
    this.notas,
    required this.avaliacao,
    required this.data,
  });



  factory EvaluationReport.fromDB(Map<String, dynamic> map){
    return EvaluationReport(

      notas : map['notas'],
      avaliacao: map['avaliacao'],
      data:   DateTime.parse(map['data'])

    );
  }





  @override
  String toString() {
    return 'Avaliacao(notas: $notas, avaliacao: $avaliacao, data: $data)';
  }
}

