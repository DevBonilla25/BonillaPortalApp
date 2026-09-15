import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:bonilla_portal/core/network/environment.dart';
import 'package:bonilla_portal/core/domain/user.dart';

import 'package:http/http.dart' as http;
import 'package:path/path.dart';

import 'package:bonilla_portal/core/network/api_helper.dart';
import 'package:bonilla_portal/core/domain/response_api.dart';

class UsersProvider {
  final String _url = Environment.apiBonillaPortal;
  final String _api = '/api/ApiAccess';

  BuildContext? context;
  User? sessionUser;
  String token = '';

  Future<void> init(BuildContext? context, {String? token}) async {
    this.context = context;
    this.token = token ?? '';
  }

  Future<ResponseApi> create(
    String firstName,
    String lastName,
    String userName,
    String email,
    String password,
    String confirmPassword,
  ) async {
    try {
      // Combinamos directamente la URL base con el path específico
      Uri url = Uri.parse('$_url$_api/register');
      String bodyParams = json.encode({
        'firstName': firstName,
        'lastName': lastName,
        'userName': userName,
        'email': email,
        'password': password,
        'confirmPassword': confirmPassword,
      });
      Map<String, String> headers = {'Content-type': 'application/json'};

      var connectivityResult = await (Connectivity().checkConnectivity());
      if (connectivityResult == ConnectivityResult.none) {
        return ResponseApi(
          detail:
              'No tienes acceso a Internet. Conéctese a una red Wi-Fi o de datos móviles.',
          //succeced: false,
          title: "",
          data: null,
        );
      }

      final response = await http.post(url, headers: headers, body: bodyParams);
      final data = json.decode(response.body);
      ResponseApi responseApi = ResponseApi.fromJson(data);
      //return responseApi;

      if (responseApi.status == 201) {
        // Registro exitoso, maneja la respuesta como desees
        print('Usuario registrado exitosamente');
      } else {
        // Error en el registro, maneja la respuesta como desees
        print('Error al registrar usuario: ${responseApi.detail}');
      }

      return responseApi;
    } catch (e) {
      print('Error: $e');
      return ResponseApi(
        detail: 'Error de conexión',
        title: '',
        //succeced: false,
        //errors: [],
      );
    }
  }

  Future<User> getUserById(String userId) async {
    try {
      //Uri url = Uri.http(_url, '$_api/findById/$id');
      Uri url = Uri.parse('$_url$_api/GetUserById?userId=$userId');
      Map<String, String> headers = {
        'Content-type': 'application/json',
        // aqui va una (,)para continuar la linea de abajo
        //'Authorization': sessionUser.sessionToken
      };

      // Utiliza ApiHelper para realizar la solicitud GET y obtener la respuesta
      final http.Response res = await ApiHelper.get(url.toString());
      //final res = await http.get(url, headers: headers);
      //print('Raw response: ${res.body}');

      /*
      if (res.statusCode == 401) {// NO AUTORIZDO -- Pero me sale 500
        Fluttertoast.showToast(msg: 'Tu session expiro');
        new SharedPref().logout(context);
      }
       */

      if (res.statusCode == 200) {
        // Decodifica la respuesta JSON
        final envelope = readResponse(json.decode(res.body));
        Map<String, dynamic> data = Map<String, dynamic>.from(
          envelope.data as Map,
        );
        print(
          'Raw Response - User data: $data',
        ); // Verifica los datos decodificados

        // Mapea el JSON a un objeto User
        User user = User.fromJson(data);
        return user;
      } else {
        throw Exception('Failed to load user');
      }
    } catch (e) {
      print('Error: $e');
      rethrow;
    }
  }

  Future<List<User>> getUsers() async {
    try {
      //Uri url = Uri.http(_url, '$_api/findById/$id');
      Uri url = Uri.parse('$_url$_api/GetUsers');
      Map<String, String> headers = {
        'Content-type':
            'application/json', // aqui va una (,)para continuar la linea de abajo
        //'Authorization': sessionUser.sessionToken
      };

      // Utiliza ApiHelper para realizar la solicitud GET y obtener la respuesta
      final http.Response res = await ApiHelper.get(url.toString());
      //final res = await http.get(url, headers: headers);
      print('Raw response: ${res.body}');

      /*
      if (res.statusCode == 401) {// NO AUTORIZDO -- Pero me sale 500
        Fluttertoast.showToast(msg: 'Tu session expiro');
        new SharedPref().logout(context);
      }
       */

      // Decodifica la respuesta JSON, que debe ser una lista
      final envelope = readResponse(json.decode(res.body));
      List<dynamic> data = List<dynamic>.from(envelope.data as List);

      // Mapea cada elemento JSON a un objeto User
      List<User> users = data.map((item) => User.fromJson(item)).toList();
      return users;
    } catch (e) {
      print('Error: $e');
      return <User>[];
    }
  }

  Future<ResponseApi> createWithImage(User user) async {
    try {
      Uri url = Uri.http(_url, '$_api/create');
      String bodyParams = json.encode(user);

      Map<String, String> headers = {'Content-type': 'application/json'};

      final res = await http.post(url, headers: headers, body: bodyParams);
      final data = json.decode(res.body);
      ResponseApi responseApi = ResponseApi.fromJson(data);
      return responseApi;
    } catch (e) {
      print('Error: $e');
      return ResponseApi(title: 'Error', detail: e.toString(), status: 500);
    }
  }

  /* Future<Stream> createWithImage(User user, File image) async {
    try {
      Uri url = Uri.http(_url, '$_api/create');
      final request = http.MultipartRequest('POST', url);

      if(image != null) {
        request.files.add(http.MultipartFile(
          'image',
          http.ByteStream(image.openRead().cast()),
          await image.length(),
          filename: basename(image.path)
        ));
      }

      request.fields['user'] = json.encode(user);
      final response = await request.send(); // ENVIAR LA PETICION
      return response.stream.transform(utf8.decoder);
    }
    catch(e) {
      print('Error: $e');
      return null;
    }
  }
 */

  Future<Stream> update(User user, File? image) async {
    try {
      Uri url = Uri.http(_url, '$_api/update');
      final request = http.MultipartRequest('PUT', url);
      //request.headers['Authorization'] = token;

      if (image != null) {
        request.files.add(
          http.MultipartFile(
            'image',
            http.ByteStream(image.openRead().cast()),
            await image.length(),
            filename: basename(image.path),
          ),
        );
      }

      request.fields['user'] = json.encode(user);
      final response = await request.send(); // ENVIAR LA PETICION

      /*
      if(response.statusCode == 401) {
        Fluttertoast.showToast(msg: 'Tu session expiro');
        new SharedPref().logout(context);
      }
       */

      return response.stream.transform(utf8.decoder);
    } catch (e) {
      print('Error: $e');
      return Stream<String>.empty();
    }
  }

  Future<ResponseApi> updateNotificationToken(
    String idUser,
    String token,
  ) async {
    try {
      Uri url = Uri.http(_url, '$_api/updateNotificationToken');
      String bodyParams = json.encode({
        'id': idUser,
        'notification_token': token,
      });
      Map<String, String> headers = {'Content-type': 'application/json'};
      final response = await http.put(url, headers: headers, body: bodyParams);
      final data = json.decode(response.body);
      ResponseApi responseApi = ResponseApi.fromJson(data);
      return responseApi;
    } catch (e) {
      print('Error: $e');
      return ResponseApi(title: 'Error', detail: e.toString(), status: 500);
    }
  }

  /*
  Future<Object> login(String user, String password) async {
    try {
      Uri url = Uri.parse('$_url$_api/authenticate');
      String bodyParams = json.encode({
        'user': user,
        'password': password,
      });
      Map<String, String> headers = {
        'Content-type': 'application/json',
      };

      var connectivityResult = await (Connectivity().checkConnectivity());
      if (connectivityResult == ConnectivityResult.none) {
        return ResponseApi(
            message: 'No tienes acceso a Internet. Conéctese a una red Wi-Fi o de datos móviles.',
            succeced: false,
            errors: ["No Internet"],
            data: null
        );
      }

      // Realiza la solicitud POST y obtiene la respuesta
      final response = await http.post(url, headers: headers, body: bodyParams);

      // Verifica si la respuesta tiene un código de estado 200 (éxito)
      if (response.statusCode == 200) {
        // Parsea la respuesta JSON
        final responseData = jsonDecode(response.body);
        ResponseApi responseApi = ResponseApi.fromJson(responseData);
        return responseApi;
      } else {
        // La solicitud falló con un código de estado diferente de 200
        final responseData = jsonDecode(response.body);
        ResponseApi responseApi = ResponseApi.fromJson(responseData);
        return responseApi;
      }
    } catch (e) {
      // Ocurrió un error durante la solicitud
      print('Error: $e');
      return ResponseApi(
        message: 'Error de conexión',
        succeced: false, errors: [],
      );
    }
  }

   */

  Future<Object> login(
    String user,
    String password,
    String firebaseToken,
  ) async {
    try {
      // Construye la URL con los parámetros de usuario y contraseña
      //Uri url = Uri.parse('https://equipoti-001-site1.ftempurl.com/api/ApiAccess/Login?User=$user&Password=$password');
      //Uri url = Uri.http('$_url$_api/Login?User=$user&Password=$password');
      Uri url = Uri.parse(
        '$_url$_api/Login?User=$user&Password=$password&firebaseToken=$firebaseToken',
      );

      /* SOLO ESTE METODO FUNCIONA CUADNO NO HAY INTERNET
      // Verifica la conectividad a internet
      var connectivityResult = await (Connectivity().checkConnectivity());
      if (connectivityResult == ConnectivityResult.none) {
        return ResponseApi(
          detail: 'No tienes acceso a Internet. Conéctate a una red Wi-Fi o de datos móviles.',
          title: "No Internet",
          //Usa corchetes porque en el modelo errors es una lista dynamic
          //errors: ["No Internet"],
        );
      }

       */

      // Utiliza ApiHelper para realizar la solicitud GET y obtener la respuesta
      final http.Response res = await ApiHelper.get(url.toString());
      print('Raw response: ${res.body}');

      /*
      // Realiza la solicitud GET y obtiene la respuesta
      final res = await http.get(url);
      print('Raw response: ${res.body}');
       */

      // Verifica si la respuesta tiene un código de estado 200 (éxito)
      if (res.statusCode == 200 || res.statusCode == 201) {
        // Aquí asumimos que el servidor devuelve directamente el objeto User en formato JSON
        final envelope = readResponse(jsonDecode(res.body));
        final responseData = envelope.data;
        if (responseData is Map) {
          // Si la respuesta es un JSON válido que contiene los datos del usuario
          User user = User.fromJson(Map<String, dynamic>.from(responseData));
          return user;
        }
        ResponseApi responseApi = ResponseApi.fromJson(responseData);
        return responseApi;
      } else {
        // La solicitud falló con un código de estado diferente de 200
        final responseData = jsonDecode(res.body);
        ResponseApi responseApi = ResponseApi.fromJson(responseData);
        return responseApi;
      }
    } catch (e) {
      // Ocurrió un error durante la solicitud
      print('Error: $e');
      return ResponseApi(title: 'Error', detail: e.toString(), status: 500);
    }
  }
}
