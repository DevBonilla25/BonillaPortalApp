import 'dart:convert';

import 'package:bonilla_portal/src/models/pallet.dart';


Transfer transferFromJson(String str) => Transfer.fromJson(json.decode(str));

String transferToJson(Transfer data) => json.encode(data.toJson());

class Transfer {
  String id;
  String codigoInterno;
  DateTime fechaEnvio;
  DateTime fechaRecibo;
  DateTime fechaRechazo;
  DateTime fechaAnulado;
  String idUserEnvia;
  String nombreUserEnvia;
  String idUserRecibe;
  String nombreUserRecibe;
  String estado;
  String descEstado;
  String foto;
  String fotoFile;
  String observaciones;
  List<Pallet> palets = [];
  String uqChecked;
  String jsonPalets;
  String userList;
  List<int> imageArray;  // Campo para la imagen en bytes
  List<Transfer> toList = [];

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
    this.imageArray,  // Inicializar el campo de la imagen

  });

  factory Transfer.fromJson(Map<String, dynamic> json) => Transfer(
    id: json["id"] is int ? json["id"].toString() : json["id"],
    codigoInterno: json["codigoInterno"],
    fechaEnvio: DateTime.parse(json["fechaEnvio"]),
    fechaRecibo: DateTime.parse(json["fechaRecibo"]),
    fechaRechazo: DateTime.parse(json["fechaRechazo"]),
    fechaAnulado: DateTime.parse(json["fechaAnulado"]),
    idUserEnvia: json["idUserEnvia"] is int ? json["idUserEnvia"].toString() : json["idUserEnvia"],
    nombreUserEnvia: json["nombreUserEnvia"],
    idUserRecibe: json["idUserRecibe"] is int ? json["idUserRecibe"].toString() : json["idUserRecibe"],
    nombreUserRecibe: json["nombreUserRecibe"],
    estado: json["estado"],
    descEstado: json["descEstado"],
    foto: json["foto"],
    fotoFile: json["fotoFile"],
    palets: json["palets"] != null
        ? List<Pallet>.from(json["palets"].map((model) => Pallet.fromJson(model)))
        : [],
    //palets: json["palets"] != null ? List<Pallet>.from(json["palets"].map((model) => model is Pallet ? model : Pallet.fromJson(model))) ?? [] : [],
    //palets: json["palets"] != null ? List<Pallet>.from(json["palets"].map((model) => Pallet.fromJson(model))) ?? [] : [],
    observaciones: json["observaciones"],
    uqChecked: json["uqChecked"],
    jsonPalets: json["jsonPalets"],
    userList: json["userList"],
    imageArray: json["imageArray"] != null ? List<int>.from(json["imageArray"]) : null,  // Convertir la imagen a un arreglo de bytes
    //address: json["listadress"] != null ? List<Address>.from(json["listadress"].map((model) => Address.fromJson(model))) ?? [] : [],
    //client: json["client"] != null ? List<Product>.from(json["products"].map((model) => Product.fromJson(model))) ?? [] : [],

  );

  Transfer.fromJsonList(List<dynamic> jsonList) {
    if (jsonList == null) return;
    for (var item in jsonList) {
      Transfer transfer = Transfer.fromJson(item);
      print('hola direccion ${transfer.palets}');
      toList.add(transfer);
    }
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "codigoInterno": codigoInterno,
    "fechaEnvio": fechaEnvio?.toIso8601String(),
    "fechaRecibo": fechaRecibo?.toIso8601String(), // Asegurarse de que se envíen solo si no son nulos
    "fechaRechazo": fechaRechazo?.toIso8601String(),
    "fechaAnulado": fechaAnulado?.toIso8601String(),
    "idUserEnvia": idUserEnvia,
    "nombreUserEnvia": nombreUserEnvia,
    "idUserRecibe": idUserRecibe,
    "nombreUserRecibe": nombreUserRecibe,
    "estado": estado,
    "descEstado": descEstado,
    "foto": foto,
    "fotoFile": fotoFile,
    "observaciones": observaciones,
    "palets": palets?.map((pallet) => pallet.toJson())?.toList(),
    "uqChecked": uqChecked,
    "jsonPalets": jsonPalets,  // Debe enviarse como un string con la lista de IDs en formato JSON
    "userList": userList,
    "imageArray": imageArray,  // Incluir el arreglo de bytes de la imagen (si aplica)
  };

}
