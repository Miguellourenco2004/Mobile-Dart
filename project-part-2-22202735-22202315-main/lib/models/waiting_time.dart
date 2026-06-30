class TriagemNivel {
  String? color;
  int? time;
  int? people;

  TriagemNivel({this.color, this.time, this.people});

  @override
  String toString() {
    return 'TriagemNivel{color: $color, time: $time, people: $people}';
  }

  Map<String, dynamic> toDb() {
    return {
      'color': color,
      'time': time,
      'people': people,
    };
  }


  factory TriagemNivel.fromDB(Map<String, dynamic> map) {
    return TriagemNivel(
      color: map['color'],
      time: map['time'],
      people: map['people']
    );
  }



}

class WaitingTime {
  String? lastUpdate;
  String? description;
  List<TriagemNivel>? temposDeEspera;

  WaitingTime({
    this.lastUpdate,
    this.description,
    this.temposDeEspera,
  });



  factory WaitingTime.fromMap(Map<String, dynamic> map) {
    return WaitingTime(
      lastUpdate: map['LastUpdate'],
      description: map['Emergency']['Description'],
      temposDeEspera: [
        TriagemNivel(
            color: "Red",
            time: map['Red']['Time'],
            people: map['Red']['Length']),
        TriagemNivel(
            color: "Orange",
            time: map['Orange']['Time'],
            people: map['Orange']['Length']),
        TriagemNivel(
            color: "Yellow",
            time: map['Yellow']['Time'],
            people: map['Yellow']['Length']),
        TriagemNivel(
            color: "Green",
            time: map['Green']['Time'],
            people: map['Green']['Length']),
        TriagemNivel(
            color: "Blue",
            time: map['Blue']['Time'],
            people: map['Blue']['Length'])
      ],
    );
  }

  Map<String, dynamic> toDb() {
    return {
      'lastUpdate': lastUpdate,
      'description': description,
    };
  }

  factory WaitingTime.fromDB(Map<String, dynamic> map) {
    return WaitingTime(
      lastUpdate: map['lastUpdate'],
      description: map['description'],
    );
  }

  @override
  String toString() {
    return 'WaitingTime{lastUpdate: $lastUpdate, description: $description, temposDeEspera: $temposDeEspera}';
  }
}
