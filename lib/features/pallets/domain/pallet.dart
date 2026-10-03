import 'dart:convert';

Pallet productFromJson(String str) => Pallet.fromJson(json.decode(str));

String productToJson(Pallet data) => json.encode(data.toJson());

class Pallet {
  String? id;
  String? descripcion;
  String? observaciones;
  String? estado;
  String? descEstado;
  DateTime? fechaCreacion;
  String? applicationUserId;
  String? applicationUserName;
  String? rolUser;
  bool? isSelected;
  String? userList;
  String? estatusList;
  String? image1;
  String? estadoDetalle;
  String? descEstadoDetalle;
  DateTime? fechaEstadoDetalle;
  String? observacionesDetalle;
  int? idDetalleOrigen;
  String? applicationUserIdResuelveDetalle;
  List<Pallet> toList = [];

  Pallet({
    this.id,
    this.descripcion,
    this.observaciones,
    this.estado,
    this.descEstado,
    this.fechaCreacion,
    this.applicationUserId,
    this.applicationUserName,
    this.rolUser,
    this.isSelected,
    this.userList,
    this.estatusList,
    this.image1,
    this.estadoDetalle,
    this.descEstadoDetalle,
    this.fechaEstadoDetalle,
    this.observacionesDetalle,
    this.idDetalleOrigen,
    this.applicationUserIdResuelveDetalle,
  });

  factory Pallet.fromJson(Map<String, dynamic> json) => Pallet(
    id: json["id"] is int ? json["id"].toString() : json["id"],
    descripcion: json["descripcion"],
    observaciones: json["observaciones"],
    estado: json["estado"],
    descEstado: json["descEstado"],
    fechaCreacion: json['fechaCreacion'] != null
        ? DateTime.parse(json['fechaCreacion'])
        : DateTime.now(),
    applicationUserId: json["applicationUserId"],
    applicationUserName: json["applicationUserName"],
    rolUser: json["rolUser"],
    isSelected: json['isSelected'] ?? false,
    userList: json["userList"],
    estatusList: json["estatusList"],
    image1: json["image1"],
    estadoDetalle: json['estadoDetalle']?.toString(),
    descEstadoDetalle: json['descEstadoDetalle']?.toString(),
    fechaEstadoDetalle: json['fechaEstadoDetalle'] != null
        ? DateTime.tryParse(json['fechaEstadoDetalle'].toString())
        : null,
    observacionesDetalle: json['observacionesDetalle']?.toString(),
    idDetalleOrigen: json['idDetalleOrigen'] is int
        ? json['idDetalleOrigen']
        : int.tryParse(json['idDetalleOrigen']?.toString() ?? ''),
    applicationUserIdResuelveDetalle: json['applicationUserIdResuelveDetalle']
        ?.toString(),
  );

  Pallet.fromJsonList(List<dynamic>? jsonList) {
    if (jsonList == null) return;
    for (final item in jsonList) {
      final pallet = Pallet.fromJson(item);
      toList.add(pallet);
    }
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "descripcion": descripcion,
    "observaciones": observaciones,
    "estado": estado,
    "descEstado": descEstado,
    "fechaCreacion": fechaCreacion?.toIso8601String(),
    "applicationUserId": applicationUserId,
    "applicationUserName": applicationUserName,
    "rolUser": rolUser,
    "isSelected": isSelected,
    "userList": userList,
    "estatusList": estatusList,
    "image1": image1,
    "estadoDetalle": estadoDetalle,
    "descEstadoDetalle": descEstadoDetalle,
    "fechaEstadoDetalle": fechaEstadoDetalle?.toIso8601String(),
    "observacionesDetalle": observacionesDetalle,
    "idDetalleOrigen": idDetalleOrigen,
    "applicationUserIdResuelveDetalle": applicationUserIdResuelveDetalle,
  };

  static bool isInteger(num value) =>
      value is int || value == value.roundToDouble();
}
