import 'dart:convert';

class ServiceBooking {
  final String id;
  final String name;
  final String cityPostal;
  final String phone;
  final String email;
  final List<ServiceItem> service;
  final String technicianId;
  final String? technician;
  final String serviceId;
  final String? category;
  final String userId;
  final String date;
  final String qty;
  final String agency;
  final String remark;
  final String time;
  final String? sharedImageByCustomer;
  final String image;
  final String? total;
  final String? received;
  final String createdAt;
  final String status;
  bool isFavLoading;

  ServiceBooking({
    required this.id,
    required this.name,
    required this.cityPostal,
    required this.phone,
    required this.email,
    required this.service,
    required this.technicianId,
    required this.technician,
    required this.serviceId,
    required this.category,
    required this.userId,
    required this.date,
    required this.qty,
    required this.agency,
    required this.remark,
    required this.status,
    required this.time,
    required this.sharedImageByCustomer,
    required this.image,
    required this.total,
    required this.received,
    required this.createdAt,
    this.isFavLoading = false,
  });

  factory ServiceBooking.fromJson(Map<String, dynamic> json) {
    print("55 , ServiceBookingModel.dart , json['date']?.toString() : ${json['date']?.toString()}");

    List<ServiceItem> parsedService = [];
    if (json['service'] != null) {
      parsedService = (jsonDecode(json['service']) as List)
          .map((item) => ServiceItem.fromJson(item))
          .toList();
      print("62 , ServiceBookingModel.dart , parsedService : ${parsedService}");
    }

    return ServiceBooking(
      id: json['id'] ?? "",
      name: json['name'] ?? "",
      cityPostal: json['city_postal'] ?? "",
      phone: json['phone'] ?? "",
      email: json['email'] ?? "",
      service: parsedService,
      technicianId: json['technician_id'] ?? "",
      technician: json['technician'] ?? "",
      serviceId: json['service_id'] ?? "",
      category: json['category'] ?? "",
      userId: json['user_id'] ?? "",
      date: json['date'] ?? "",
      qty: json['qty'] ?? "",
      agency: json['agency'] ?? "",
      remark: json['remark'] ?? "",
      time: json['time'] ?? "",
      sharedImageByCustomer: json['shared_image_by_customer'] ?? "",
      image: json['image'] ?? "",
      total: json['total'] ?? "",
      received: json['received'] ?? "",
      createdAt: json['created_at'] ?? "",
      status: json['status'] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'city_postal': cityPostal,
      'phone': phone,
      'email': email,
      'service': jsonEncode(service.map((e) => e.toJson()).toList()),
      'technician_id': technicianId,
      'technician': technician,
      'service_id': serviceId,
      'category': category,
      'user_id': userId,
      'date': date,
      'qty': qty,
      'agency': agency,
      'remark': remark,
      'time': time,
      'shared_image_by_customer': sharedImageByCustomer,
      'image': image,
      'total': total,
      'received': received,
      'created_at': createdAt,
      'status': status,
    };
  }
}

class ServiceItem {
  final String groupName;
  final String service;
  final String price;
  late String action;

  ServiceItem({
    required this.groupName,
    required this.service,
    required this.price,
    required this.action
  });

  factory ServiceItem.fromJson(Map<String, dynamic> json) {
    print("131 , ServiceBookingModel.dart , Service : ${json['service']}");

    return ServiceItem(
      groupName: json['group_name']?.toString() ?? "",
      service: json['service']?.toString() ?? "",
      price: json['price']?.toString() ?? "",
      action: json['action']?.toString() ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'group_name': groupName,
      'service': service,
      'price': price,
      'action': action,
    };
  }
}