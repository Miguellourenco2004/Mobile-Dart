import 'package:prjectcm/models/evaluation_report.dart';

import 'package:prjectcm/models/waiting_time.dart';


class Hospital {
  int? id;
  String name;
  double? latitude;
  double? longitude;
  String? address;
  int? phoneNumber;
  String? email;
  String? district;
  bool? hasEmergency;
  List<EvaluationReport> reports = [];
  double mediaAvaliacao =0.0;
  List<WaitingTime> temposEspera = [];

  Hospital({
    this.id,
    required this.name,
    this.latitude,
    this.longitude,
    this.address,
    this.phoneNumber,
    this.email,
    this.district,
    this.hasEmergency,

  });


  List<EvaluationReport> get getReports => reports;


  factory Hospital.fromMap(Map<String, dynamic> map){
    return Hospital(
      id : map['Id'],
      name : map['Name'],
      latitude: map['Latitude'],
      longitude: map['Longitude'],
      address: map['Address'],
      phoneNumber: map['Phone'],
      email: map['Email'],
      district: map['District'],

    );
  }


  factory Hospital.fromDB(Map<String, dynamic> map){
    return Hospital(
      id : map['id'],
      name : map['name'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      address: map['address'],
      phoneNumber: map['phoneNumber'],
      email: map['email'],
      district: map['district'],
      hasEmergency : map['hasEmergency']== 1,
        //mediaAvaliacao : map['mediaAvaliacao'],

    );
  }


  Map<String, dynamic> toDb() {
    return {
      'id': id,
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'phoneNumber': phoneNumber,
      'email': email,
      'district': district,
      'hasEmergency': hasEmergency == true ? 1 : 0,
      'mediaAvaliacao': mediaAvaliacao,
    };
  }



  @override
  String toString() {
    return 'Hospital{id: $id, name: $name, latitude: $latitude, longitude: $longitude, address: $address, phoneNumber: $phoneNumber, email: $email, district: $district, hasEmergency: $hasEmergency, avaliacoes: $reports, mediaAvaliacao: $mediaAvaliacao, temposEspera: $temposEspera}';
  }
}