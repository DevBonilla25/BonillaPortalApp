import 'dart:convert';

import 'package:bonilla_portal/src/models/pallet.dart';
import 'package:bonilla_portal/src/models/user.dart';



Order orderFromJson(String str) => Order.fromJson(json.decode(str));
//Address addressFromJson(String str) => Address.fromJson(json.decode(str));

String orderToJson(Order data) => json.encode(data.toJson());

class Order {
  String id;
  String status;
  int timestamp;
  List<Pallet> products = [];
  List<Order> toList = [];
  User client;
  String phone;

  Order({
    this.id,
    this.status,
    this.timestamp,
    this.products,
    this.client,
    this.phone, idClient,
  });

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json["id"] is int ? json["id"].toString() : json["id"],
        idClient: json["id_client"] is int
            ? json["id_client"].toString()
            : json["id_client"],
        status:
            json["status"] is int ? json["status"].toString() : json["status"],
        timestamp: json["timestamp"] is String
            ? int.parse(json["timestamp"])
            : json["timestamp"],
        products: json["products"] != null
            ? List<Pallet>.from(
                    json["products"].map((model) => Pallet.fromJson(model))) ??
                []
            : [],
        //address: json["listadress"] != null ? List<Address>.from(json["listadress"].map((model) => Address.fromJson(model))) ?? [] : [],

        //client: json["client"] != null ? List<Product>.from(json["products"].map((model) => Product.fromJson(model))) ?? [] : [],

        client: json["client"] is String
            ? userFromJson(json["client"])
            : User.fromJson(json["client"] ?? {}), phone: '',
        );

  Order.fromJsonList(List<dynamic> jsonList) {
    if (jsonList == null) return;
    for (var item in jsonList) {
      Order order = Order.fromJson(item);
      //print('hola direccion ${order.direccion}');
      toList.add(order);
    }
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "status": status,
        "timestamp": timestamp,
        "products": products,
        "client": client,
        "phone": phone,
      };
}
