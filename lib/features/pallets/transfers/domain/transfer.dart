import 'dart:convert';

import 'package:bonilla_portal/features/pallets/domain/pallet.dart';

Transfer transferFromJson(String str) => Transfer.fromJson(json.decode(str));

String transferToJson(Transfer data) => json.encode(data.toJson());

class Transfer {
  String? id;
  String? codigoInterno;
  DateTime? fechaEnvio;
  DateTime? fechaRecibo;
  DateTime? fechaRechazo;
  DateTime? fechaAnulado;
  String? idUserEnvia;
  String? nombreUserEnvia;
  String? idUserRecibe;
  String? nombreUserRecibe;
  String? estado;
  String? descEstado;
  String? foto;
  String? fotoFile;
  String? observaciones;
  List<Pallet>? palets = [];
  String? uqChecked;
  String? jsonPalets;
  String? userList;
  List<int>? imageArray;
  List<Transfer>? toList = [];

  Transfer({
    this.id,
    this.codigoInterno,
    this.fechaEnvio,
    this.fechaRecibo,
    this.fechaRechazo,
    this.fechaAnulado,
    this.idUserEnvia,
    this.nombreUserEnvia,
    this.idUserRecibe,
    this.nombreUserRecibe,
    this.estado,
    this.descEstado,
    this.foto,
    this.fotoFile,
    this.observaciones,
    this.palets,
    this.uqChecked,
    this.jsonPalets,
    this.userList,
    this.imageArray,
  });

  factory Transfer.fromJson(Map<String, dynamic> json) => Transfer(
        id: json["id"] is int ? json["id"].toString() : json["id"],
        codigoInterno: json["codigoInterno"],
        fechaEnvio: _toDate(json["fechaEnvio"]),
        fechaRecibo: _toDate(json["fechaRecibo"]),
        fechaRechazo: _toDate(json["fechaRechazo"]),
        fechaAnulado: _toDate(json["fechaAnulado"]),
        idUserEnvia: json["idUserEnvia"] is int
            ? json["idUserEnvia"].toString()
            : json["idUserEnvia"],
        nombreUserEnvia: json["nombreUserEnvia"],
        idUserRecibe: json["idUserRecibe"] is int
            ? json["idUserRecibe"].toString()
            : json["idUserRecibe"],
        nombreUserRecibe: json["nombreUserRecibe"],
        estado: json["estado"],
        descEstado: json["descEstado"],
        foto: json["foto"],
        fotoFile: json["fotoFile"],
        palets: json["palets"] != null
            ? List<Pallet>.from(
                json["palets"].map((model) => Pallet.fromJson(model)),
              )
            : [],
        observaciones: json["observaciones"],
        uqChecked: json["uqChecked"],
        jsonPalets: json["jsonPalets"],
        userList: json["userList"],
        imageArray: json["imageArray"] != null
            ? List<int>.from(json["imageArray"])
            : null,
      );

  Transfer.fromJsonList(List<dynamic>? jsonList) {
    if (jsonList == null) return;
    for (var item in jsonList) {
      final transfer = Transfer.fromJson(item);
      print('hola direccion ${transfer.palets}');
    }
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "codigoInterno": codigoInterno,
        "fechaEnvio": _toUtcIso(fechaEnvio),
        "fechaRecibo": _toUtcIso(fechaRecibo),
        "fechaRechazo": _toUtcIso(fechaRechazo),
        "fechaAnulado": _toUtcIso(fechaAnulado),
        "idUserEnvia": idUserEnvia,
        "nombreUserEnvia": nombreUserEnvia,
        "idUserRecibe": idUserRecibe,
        "nombreUserRecibe": nombreUserRecibe,
        "estado": estado,
        "descEstado": descEstado,
        "foto": foto,
        "fotoFile": fotoFile,
        "observaciones": observaciones,
        "palets": palets?.map((pallet) => pallet.toJson()).toList(),
        "uqChecked": uqChecked,
        "jsonPalets": jsonPalets,
        "userList": userList,
        "imageArray": imageArray,
      };

  static DateTime? _toDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    final raw = value.toString();
    if (raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  static String? _toUtcIso(DateTime? value) {
    if (value == null) return null;
    return value.toUtc().toIso8601String();
  }
}
