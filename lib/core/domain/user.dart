import 'dart:convert';

User userFromJson(String str) => User.fromJson(json.decode(str));

String userToJson(User data) => json.encode(data.toJson());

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
  List<String> rolesList;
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
    List<String>? rolesList,
    this.fullName,
  }) : rolesList = rolesList ?? <String>[];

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
        rolesList: json["rolesList"] == null
            ? []
            : List<String>.from(json['rolesList']),
        fullName: json["fullName"],
      );

  User.fromJsonList(List<dynamic>? jsonList) : rolesList = <String>[] {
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
