import 'dart:convert';
import 'dart:io';
import 'package:bonilla_portal/src/models/transfer.dart';
import 'package:flutter/cupertino.dart';
import 'package:bonilla_portal/src/api/environment.dart';
import 'package:bonilla_portal/src/models/order.dart';
import 'package:bonilla_portal/src/models/response_api.dart';
import 'package:bonilla_portal/src/models/user.dart';
import 'package:http/http.dart' as http;


class TransfersProvider {

  final String _url = Environment.apiBonillaPortal;
  final String _api = '/api/ApiAccess';
  BuildContext? context;
  User? sessionUser;

  Future<void> init(BuildContext? context, User? sessionUser) async {
    this.context = context;
    this.sessionUser = sessionUser;
  }


    Future<bool> createReclamo(Transfer transfer) async {
      try {
        // Convertir el objeto Transfer a JSON (como string) y remover los campos nulos
        Map<String, dynamic> transferMap = transfer.toJson();
        transferMap.removeWhere((key, value) => value == null); // Elimina los valores nulos
        String jsonBody = jsonEncode(transferMap);
        print('Cuerpo de la solicitud (JSON String): $jsonBody');
        // Definir la URL de la solicitud
        Uri url = Uri.parse('$_url$_api/AddReclamo');

        // Crear un objeto MultipartRequest en lugar de una solicitud POST normal
        var request = http.MultipartRequest('POST', url);


        // Agregar los datos de transferencia como campos en el formulario
        request.fields['codigoInterno'] = transfer.codigoInterno ?? '';
        request.fields['fechaEnvio'] = transfer.fechaEnvio?.toIso8601String() ?? '';
        request.fields['idUserEnvia'] = transfer.idUserEnvia ?? '';
        request.fields['nombreUserEnvia'] = transfer.nombreUserEnvia ?? '';
        request.fields['estado'] = transfer.estado ?? '';
        request.fields['jsonPalets'] = transfer.jsonPalets ?? '';

        // Definir los encabezados si es necesario
        request.headers['Content-Type'] = 'multipart/form-data';

        // Enviar la solicitud multipart y obtener la respuesta
        var response = await request.send();

        // Verificar la respuesta
        if (response.statusCode == 201) {
          print('Reclamo creado exitosamente');
          return true;
        } else {
          print('Error al crear el reclamo: ${response.statusCode}');
          return false;
        }
      } catch (e) {
        print('Error al enviar el reclamo: $e');
        return false;
      }
    }








  Future<bool> processTransfer(String transferenciaId, String estado, String observaciones, String imageArray) async {
    try {
      // Definir la URL de la API
      Uri url = Uri.parse('$_url$_api/ProcessTransfer');

      // Preparar el cuerpo de la solicitud
      Map<String, dynamic> body = {
        'TransferenciaId': transferenciaId,
        'Estado': estado, // "aceptar" o "rechazar"
        'Observaciones': observaciones,
        'ImageArray': imageArray ?? '', // Convertir imagen a base64 si está disponible
      };

      // Headers
      Map<String, String> headers = {
        'Content-Type': 'application/json',
      };

      // Enviar la solicitud POST
      final response = await http.post(url, headers: headers, body: jsonEncode(body));

      // Verificar si la solicitud fue exitosa
      if (response.statusCode == 201) {
        print('Transferencia procesada con éxito');
        return true;
      } else {
        print('Error al procesar la transferencia: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error durante el envío: $e');
      return false;
    }
  }

  // Método para Anular una transferencia
  Future<bool> anularTransfer(String transferenciaId, String observaciones) async {
    try {
      Uri url = Uri.parse('$_url$_api/AnularTransfer');

      // Cuerpo de la solicitud
      Map<String, dynamic> body = {
        'TransferenciaId': transferenciaId,
        'Observaciones': observaciones,
      };

      // Headers
      Map<String, String> headers = {
        'Content-Type': 'application/json',
      };

      // Enviar la solicitud POST
      final response = await http.post(url, headers: headers, body: jsonEncode(body));

      // Comprobar si la solicitud fue exitosa
      if (response.statusCode == 201) {
        print('Transferencia anulada exitosamente.');
        return true;
      } else {
        print('Error al anular la transferencia: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error durante la anulación: $e');
      return false;
    }
  }

  // Método para crear una nueva transferencia
  Future<bool> createTransfer(Transfer transfer) async {
    try {
      // Convertir el objeto Transfer a JSON (como string) y remover los campos nulos
      Map<String, dynamic> transferMap = transfer.toJson();
      transferMap.removeWhere((key, value) => value == null); // Elimina los valores nulos
      String jsonBody = jsonEncode(transferMap);
      print('Cuerpo de la solicitud (JSON String): $jsonBody');

      // Definir la URL de la solicitud
      Uri url = Uri.parse('$_url$_api/AddTransfer');

      // Definir los encabezados
      Map<String, String> headers = {
        'Content-Type': 'application/json',
      };


      // Enviar la solicitud POST
      final response = await http.post(url, headers: headers, body: jsonBody);

      // Mostrar la respuesta cruda
      print('Raw response: ${response.body}');

      // Verificar si la respuesta contiene "Ok"
      if (response.statusCode == 201 && response.body.contains('Ok')) {
        print('Transferencia creada exitosamente');
        return true;  // Indica éxito
      } else {
        print('Error al crear la transferencia: ${response.body}');
        return false;  // Indica error
      }
    } catch (e) {
      print('Error al enviar la transferencia: $e');
      return false;
    }
  }

  // Método para crear una nueva transferencia con imagen
  Future<bool> createTransferWithImage(Transfer transfer, File? imageFile) async {
    try {
      // Convertir el objeto Transfer a JSON (como string) y remover los campos nulos
      Map<String, dynamic> transferMap = transfer.toJson();
      transferMap.removeWhere((key, value) => value == null); // Elimina los valores nulos
      String jsonBody = jsonEncode(transferMap);
      print('Cuerpo de la solicitud (JSON String): $jsonBody');
      // Definir la URL de la solicitud
      Uri url = Uri.parse('$_url$_api/AddTransfer');

      // Crear un objeto MultipartRequest en lugar de una solicitud POST normal
      var request = http.MultipartRequest('POST', url);

      if (imageFile != null) {
        // Adjuntar el archivo de imagen
        var imageStream = http.ByteStream(imageFile.openRead());
      var imageLength = await imageFile.length();
      var multipartFile = http.MultipartFile(
        'FotoFile',
        // Este nombre debe coincidir con el nombre de la propiedad en el backend
        imageStream,
        imageLength,
        filename: imageFile.path
            .split('/')
            .last,
      );
      request.files.add(multipartFile);
    }
      // Agregar los datos de transferencia como campos en el formulario
      request.fields['codigoInterno'] = transfer.codigoInterno ?? '';
      request.fields['fechaEnvio'] = transfer.fechaEnvio?.toIso8601String() ?? '';
      request.fields['idUserEnvia'] = transfer.idUserEnvia ?? '';
      request.fields['nombreUserEnvia'] = transfer.nombreUserEnvia ?? '';
      request.fields['idUserRecibe'] = transfer.idUserRecibe ?? '';
      request.fields['nombreUserRecibe'] = transfer.nombreUserRecibe ?? '';
      request.fields['estado'] = transfer.estado ?? '';
      request.fields['jsonPalets'] = transfer.jsonPalets ?? '';

      // Definir los encabezados si es necesario
      request.headers['Content-Type'] = 'multipart/form-data';

      // Enviar la solicitud multipart y obtener la respuesta
      var response = await request.send();

      // Verificar la respuesta
      if (response.statusCode == 201) {
        print('Transferencia creada exitosamente');
        return true;
      } else {
        print('Error al crear la transferencia: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('Error al enviar la transferencia: $e');
      return false;
    }
  }


// Función para enviar la notificación al microservicio
  Future<void> sendNotification(String firebaseToken, String title, String body) async {
    const String url = 'http://192.168.0.168:3000/sendNotification'; // Reemplaza con la URL real de tu microservicio

    //Si vas a probar esto en un emulador, ten en cuenta que para Android debes usar
    //const String url = 'http://10.0.2.2:3000/sendNotification'; // en lugar de localhost.

    try {

      if (firebaseToken == null || firebaseToken.isEmpty) {
        print('Error al enviar notificación: Faltan datos - firebaseToken');
        return;
      }

      final response = await http.post(
        Uri.parse(url),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, dynamic>{
          'firebaseToken': firebaseToken,
          'title': title,
          'body': body,
          'data': {
            'transferId': DateTime.now().toString(),
            'status': 'new_transfer',
          }
        }),
      );

      if (response.statusCode == 200) {
        print('Notificación enviada correctamente');
      } else {
        print('Error al enviar notificación: ${response.body}');
      }
    } catch (e) {
      print('Error en la notificación: $e');
    }
  }


  Future<List<Transfer>> getTransfersByUser(String userId, {int page = 1, int pageSize = 10}) async {
    try {
      Uri url = Uri.parse('$_url$_api/GetTransfers?userId=$userId&page=$page&pageSize=$pageSize');
      Map<String, String> headers = {
        'Content-type': 'application/json',
        //'Authorization': sessionUser.sessionToken
      };
      final res = await http.get(url, headers: headers);
      print('Raw response: ${res.body}');

      /*

      if (res.statusCode == 401) {
        Fluttertoast.showToast(msg: 'Sesion expirada');
        new SharedPref().logout(context, sessionUser.id);
      }

       */

      // Decodifica la respuesta JSON, que debe ser una lista
      List<dynamic> data = json.decode(res.body);

      // Mapea cada elemento JSON a un objeto Transfer
      List<Transfer> transfer = data.map((item) => Transfer.fromJson(item)).toList();
      return transfer;

      //final data = json.decode(res.body); // CATEGORIAS
      //Transfer transfer = Transfer.fromJsonList(data);
      //return transfer.toList;
    }
    catch(e) {
      print('Error: $e');
      return [];
    }
  }

  Future<List<Transfer>> getTransfersByUserAndName(String userId, String searchTerm) async {
    try {
      Uri url = Uri.parse('$_url$_api/GetTransfers?userId=$userId&searchTerm=$searchTerm');
      //Uri url = Uri.http(_url, '$_api/findByCategoryAndProductName/$userId/$searchTerm');
      //Uri url = Uri.parse('$_url$_api/Login?User=$user&Password=$password');
      //Uri url = Uri.http(_url, '$_api/findByCategoryAndProductName/$userId/$searchTerm');
      Map<String, String> headers = {
        'Content-type': 'application/json',
        //'Authorization': sessionUser.sessionToken
      };
      final res = await http.get(url, headers: headers);
      print('Raw response: ${res.body}');
      /*

      if (res.statusCode == 401) {
        Fluttertoast.showToast(msg: 'Sesion expirada');
        new SharedPref().logout(context, sessionUser.id);
      }

       */

      // Decodifica la respuesta JSON, que debe ser una lista
      List<dynamic> data = json.decode(res.body);

      // Mapea cada elemento JSON a un objeto Transfer
      List<Transfer> transfer = data.map((item) => Transfer.fromJson(item)).toList();
      return transfer;

      //final data = json.decode(res.body);
      //Transfer transfer = Transfer.fromJsonList(data);
      //return transfer.toList;
    }
    catch(e) {
      print('Error: $e');
      return [];
    }
  }

  Future<List<Transfer>> getTransferByPallet(String Id) async {
    try {
      //Uri url = Uri.http(_url, '$_api/findByCategory/$userId');
      Uri url = Uri.parse('$_url$_api/GetTransferByPallet?Id=$Id');
      Map<String, String> headers = {
        'Content-type': 'application/json',
        //'Authorization': sessionUser.sessionToken
      };
      final res = await http.get(url, headers: headers);
      print('Raw response: ${res.body}');

      /*

      if (res.statusCode == 401) {
        Fluttertoast.showToast(msg: 'Sesion expirada');
        new SharedPref().logout(context, sessionUser.id);
      }

       */

      // Decodifica la respuesta JSON, que debe ser una lista
      List<dynamic> data = json.decode(res.body);

      // Mapea cada elemento JSON a un objeto Transfer
      List<Transfer> transfer = data.map((item) => Transfer.fromJson(item)).toList();
      return transfer;

      //final data = json.decode(res.body); // CATEGORIAS
      //Transfer transfer = Transfer.fromJsonList(data);
      //return transfer.toList;
    }
    catch(e) {
      print('Error: $e');
      return [];
    }
  }

  Future<Transfer> getTransferById3(String id) async {
    try {
      Uri url = Uri.parse('$_url$_api/GetTransferById?id=$id');
      Map<String, String> headers = {
        'Content-type': 'application/json',
      };
      final res = await http.get(url, headers: headers);
      print('Raw response: ${res.body}');

      if (res.statusCode == 200) {
        // Decodifica la respuesta JSON
        Map<String, dynamic> data = json.decode(res.body);
        print('Transfer data: $data');  // Verifica los datos decodificados

        // Mapea el JSON a un objeto Transfer
        Transfer transfer = Transfer.fromJson(data);
        return transfer;
      } else {
        throw Exception('Failed to load transfer');
      }
    } catch (e) {
      print('Error: $e');
      return Transfer();
    }
  }

  Future<Transfer> getTransferById(String id) async {
    try {

      Uri url = Uri.parse('$_url$_api/GetTransferById?id=$id');
      Map<String, String> headers = {
        'Content-type': 'application/json',
      };
      final res = await http.get(url, headers: headers);

      final data = json.decode(res.body);
      Transfer transfer = Transfer.fromJson(data);
      print('Transfer data: $data');  // Verifica los datos decodificados
      return transfer;

    }
    catch(e) {
      print('Error: $e');
      return Transfer();
    }
  }




  Future<List<Order>?> ListaExcel() async {
    try{
      Uri url = Uri.http(_url, '$_api/lista');
      Map<String, String> headers = {
        'Content-type': 'application/json'
        //'Authorization': sessionUser.sessionToken
      };
      final response = await http.get(url, headers: headers);
      /*
      if(res.statusCode == 401) {
        Fluttertoast.showToast(msg: 'Session expirada');
        new SharedPref().logout(context, sessionUser.id);
      }
       */
      final data = json.decode(response.body);
      Order product = Order.fromJsonList(data);
      return product.toList;
    }
    catch (e) {
      print('Error: $e');
      return [];
    }
  }

  Future<List<dynamic>?> getByStatus(String status) async {
    try{
      Uri url = Uri.http(_url, '$_api/findByStatus/$status');
      Map<String, String> headers = {
        'Content-type': 'application/json'
        //'Authorization': sessionUser.sessionToken
      };
      final response = await http.get(url, headers: headers);
      /*
      if(res.statusCode == 401) {
        Fluttertoast.showToast(msg: 'Session expirada');
        new SharedPref().logout(context, sessionUser.id);
      }
       */
      final data = json.decode(response.body);
      Order order = Order.fromJsonList(data);
      return order.toList;
    }
    catch (e) {
      print('Error: $e');
      return [];
    }
  }

  Future<ResponseApi?> createe(Order order) async {
    try {
      Uri url = Uri.http(_url, '$_api/create');
      String bodyParams = json.encode(order);
      Map<String, String> headers = {
        'Content-type': 'application/json'
        //'Authorization': sessionUser.sessionToken
      };
      final response = await http.post(url, headers: headers, body: bodyParams);
      /*
      if(res.statusCode == 401) {
        Fluttertoast.showToast(msg: 'Session expirada');
        new SharedPref().logout(context, sessionUser.id);
      }
       */

      final data = json.decode(response.body);
      ResponseApi responseApi = ResponseApi.fromJson(data);
      return responseApi;
    }
    catch(e) {
      print('Error: $e');
      return null;
    }
  }

  Future<ResponseApi?> updateToInUse(Order order) async {
    try {
      Uri url = Uri.http(_url, '$_api/updateToInUse');
      String bodyParams = json.encode(order);
      Map<String, String> headers = {
        'Content-type': 'application/json'
        //'Authorization': sessionUser.sessionToken
      };
      final response = await http.put(url, headers: headers, body: bodyParams);
      /*
      if(res.statusCode == 401) {
        Fluttertoast.showToast(msg: 'Session expirada');
        new SharedPref().logout(context, sessionUser.id);
      }
       */

      final data = json.decode(response.body);
      ResponseApi responseApi = ResponseApi.fromJson(data);
      return responseApi;
    }
    catch(e) {
      print('Error: $e');
      return null;
    }
  }

}