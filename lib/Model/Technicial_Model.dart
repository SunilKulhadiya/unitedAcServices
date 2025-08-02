import 'dart:ffi';

class TechnicianModel {

  final String id;
  final String Image;
  final String Name;
  final String Name_MT;
  final String Email;
  final String Address;
  final String Address_MT;
  final String Country;
  final String Country_MT;
  final String State;
  final String State_MT;
  final String City;
  final String City_MT;
  final String MobileNo;
  final String WhatsApp;
  final String WorkType;
  final String JoiningDate;
  final String Experience;
  final String LocationMap;


  TechnicianModel({
    required this.id,
    required this.Image,
    required this.Name,
    required this.Name_MT,
    required this.Email,
    required this.Address,
    required this.Address_MT,
    required this.Country,
    required this.Country_MT,
    required this.State,
    required this.State_MT,
    required this.City,
    required this.City_MT,
    required this.MobileNo,
    required this.WhatsApp,
    required this.WorkType,
    required this.JoiningDate,
    required this.Experience,
    required this.LocationMap,
  });

  factory TechnicianModel.fromJson(Map<String, dynamic> json) {
    return TechnicianModel(
      id: (json['id']).toString(),
      Image: json['image'],
      Name: json['name'],
      Name_MT: json['name_mt'],
      Email: json['email'],
      Address: json['address'],
      Address_MT: json['address_mt'],
      Country: json['country'],
      Country_MT: json['country_mt'],
      State: json['state'],
      State_MT: json['state_mt'],
      City: json['city'],
      City_MT: json['city_mt'],
      MobileNo: json['contact'],
      WhatsApp: json['whatsapp'],
      LocationMap: json['map'],
      Experience: json['experience'],
      JoiningDate: json['join_date'],
      WorkType: json['work_type'],
    );
  }

}