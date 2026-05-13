import 'dart:convert';

User userFromJson(String str) => User.fromJson(json.decode(str));

String userToJson(User data) => json.encode(data.toJson());


/*
{
"id": "a1699e25-88a3-421e-9282-88558a7d89e1",
"nombres": "Luis Fernando",
"apellidos": "Cusme",
"direccion": null,
"razonSocial": null,
"telefono": null,
"tipoDocumento": "Cedula",
"documento": "1208903706",
"email": "luis@gmail.com",
"userName": "LCusme",
"password": null,
"activo": false,
"firebaseToken": null,
"rol": "Bodeguero",
"tiposDocumentosList": null,
"rolesList": null,
"fullName": "Cusme Luis Fernando"
}

 */

class User {
  String? id;
  String? nombres;
  String? apellidos;
  String? direccion;
  String? razonSocial;
  String? telefono;
  String? tipoDocumento;
  String? documento;
  String? email;
  String? userName;
  String? password;
  bool? activo;
  String? firebaseToken;
  String? rol;
  String? tiposDocumentosList;
  List<String> rolesList = [];
  List<User> toList = [];
  String? fullName;


  User({
    this.id,
    this.nombres,
    this.apellidos,
    this.direccion,
    this.razonSocial,
    this.telefono,
    this.tipoDocumento,
    this.documento,
    this.email,
    this.userName,
    this.password,
    this.activo,
    this.firebaseToken,
    this.rol,
    this.tiposDocumentosList,
    this.rolesList = const [],
    this.fullName,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json["id"] is int ? json['id'].toString() : json["id"],
    nombres: json["nombres"],
    apellidos: json["apellidos"],
    direccion: json["direccion"],
    razonSocial: json["razonSocial"],
    telefono: json["telefono"],
    tipoDocumento: json["tipoDocumento"],
    documento: json["documento"],
    email: json["email"],
    userName: json["userName"],
    password: json["password"],
    activo: json["activo"],
    firebaseToken: json["firebaseToken"],
    rol: json["rol"],
    tiposDocumentosList: json["tiposDocumentosList"],
    //rolesList: json["rolesList"],
    rolesList: json["rolesList"] == null ? [] : List<String>.from(json['rolesList']) ?? [],
    fullName: json["fullName"],
    );


  User.fromJsonList(List<dynamic>? jsonList) {
    if (jsonList == null) return;
    for (final item in jsonList) {
      final user = User.fromJson(item);
      toList.add(user);
    }
  }


  Map<String, dynamic> toJson() => {

    "id": id,
    "nombres": nombres,
    "apellidos": apellidos,
    "direccion": direccion,
    "razonSocial": razonSocial,
    "telefono": telefono,
    "tipoDocumento": tipoDocumento,
    "documento": documento,
    "email": email,
    "userName": userName,
    "password": password,
    "activo": activo,
    "firebaseToken": firebaseToken,
    "rol": rol,
    "tiposDocumentosList": tiposDocumentosList,
    "rolesList": rolesList,
    "fullName": fullName,


  };


}



