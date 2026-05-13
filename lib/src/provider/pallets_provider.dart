import 'dart:convert';
import 'dart:io';
import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:bonilla_portal/src/api/environment.dart';
import 'package:bonilla_portal/src/models/pallet.dart';
import 'package:bonilla_portal/src/models/user.dart';


import 'package:http/http.dart' as http;

import 'package:path/path.dart';

class PalletsProvider {

  final String _url = Environment.apiBonillaPortal;
  final String _api = '/api/ApiAccess';
  BuildContext? context;
  User? sessionUser;

  Future<void> init(BuildContext? context, User? sessionUser) async {
    this.context = context;
    this.sessionUser = sessionUser;
  }

  /*

  Future<List<Pallet>> getPaletsByUser(String idUser) async {
    try {
      //Uri url = Uri.http(_url, '$_api/findByCategory/$idUser');
      Uri url = Uri.parse('$_url$_api/GetPalets/${idUser}');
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
      final data = json.decode(res.body); // CATEGORIAS
      Pallet pallet = Pallet.fromJsonList(data);
      return pallet.toList;
    }
    catch(e) {
      print('Error: $e');
      return [];
    }
  }


   */



  Future<List<Pallet>> getPaletsByUser(String idUser, {String searchTerm = '', int page = 1, int pageSize = 10}) async {
    try {
      // Construir la URL con los parámetros de paginación y búsqueda
      Uri url = Uri.parse('$_url$_api/GetPaletsByUser?userId=$idUser&searchTerm=$searchTerm&page=$page&pageSize=$pageSize');

      // Configuración de los headers de la solicitud
      Map<String, String> headers = {
        'Content-type': 'application/json',
      };

      // Realizar la solicitud HTTP GET
      final res = await http.get(url, headers: headers);

      // Decodificar la respuesta JSON, que debe ser una lista
      List<dynamic> data = json.decode(res.body);

      // Mapear cada elemento JSON a un objeto Pallet
      List<Pallet> pallets = data.map((item) => Pallet.fromJson(item)).toList();

      return pallets;

    } catch (e) {
      print('Error: $e');
      return [];
    }
  }


  Future<List<Pallet>> getAllPalets({String searchTerm = '', int page = 1, int pageSize = 10}) async {
    try {
      // Construir la URL con los parámetros de paginación y búsqueda
      Uri url = Uri.parse('$_url$_api/GetAllPalets?searchTerm=$searchTerm&page=$page&pageSize=$pageSize');

      // Configuración de los headers de la solicitud
      Map<String, String> headers = {
        'Content-type': 'application/json',
      };

      // Realizar la solicitud HTTP GET
      final res = await http.get(url, headers: headers);

      // Decodificar la respuesta JSON, que debe ser una lista
      List<dynamic> data = json.decode(res.body);

      // Mapear cada elemento JSON a un objeto Pallet
      List<Pallet> pallets = data.map((item) => Pallet.fromJson(item)).toList();

      return pallets;

    } catch (e) {
      print('Error: $e');
      return [];
    }
  }







  Future<List<Pallet>> listProductsRecentAdd() async {
    try{
      Uri url = Uri.http(_url, '$_api/listProductsRecentAdd');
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
      Pallet pallet = Pallet.fromJsonList(data);
      return pallet.toList;
    }
    catch (e) {
      print('Error: $e');
      return [];
    }
  }

  Future<List<Pallet>> listProductsRandom() async {
    try{
      Uri url = Uri.http(_url, '$_api/listProductsRandom');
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
      Pallet product = Pallet.fromJsonList(data);
      return product.toList;
    }
    catch (e) {
      print('Error: $e');
      return [];
    }
  }

  Future<List<Pallet>> getBySubcategory(String idSubcategory) async {
    try{
      Uri url = Uri.http(_url, '$_api/findBySubcategory/$idSubcategory');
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
      Pallet product = Pallet.fromJsonList(data);
      return product.toList;
    }
    catch (e) {
      print('Error: $e');
      return [];
    }
  }

  Future<List<Pallet>> getByCategory(String idCategory) async {
    try{
      Uri url = Uri.http(_url, '$_api/findByCategory/$idCategory');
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
      Pallet product = Pallet.fromJsonList(data);
      return product.toList;
    }
    catch (e) {
      print('Error: $e');
      return [];
    }
  }

  Future<List<Pallet>> ListahOTEL() async {
    try{
      Uri url = Uri.http(_url, '$_api/habitacion');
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
      Pallet product = Pallet.fromJsonList(data);
      return product.toList;
    }
    catch (e) {
      print('Error: $e');
      return [];
    }
  }

  Future<Pallet?> eliminarHotel(String id)async{
  
    
    try {
      Uri url = Uri.http(_url, '$_api/eliminar/$id');
     
      final res = await http.delete(url);
      
      final data = json.decode(res.body);
      Pallet user = Pallet.fromJson(data);
      return user;

    } catch (e) {
      print('Error: $e');
      return null;
    }
  }


  Future<List<Pallet>> getByCategoryAndProductName(String idCategory, String productName) async {
    try{
      Uri url = Uri.http(_url, '$_api/findByCategoryAndProductName/$idCategory/$productName');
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
      Pallet product = Pallet.fromJsonList(data);
      return product.toList;
    }
    catch (e) {
      print('Error: $e');
      return [];
    }
  }

  Future<Stream<dynamic>?> create(Pallet product, List<File> images) async {
    try {
      Uri url = Uri.http(_url, '$_api/create');
      final request = http.MultipartRequest('POST', url);

      for (int i = 0; i < images.length; i++) {
        request.files.add(http.MultipartFile(
            'image',
            http.ByteStream(images[i].openRead().cast()),
            await images[i].length(),
            filename: basename(images[i].path)
        ));
      }

      request.fields['product'] = json.encode(product);
      final response = await request.send(); // ENVIAR LA PETICION
      return response.stream.transform(utf8.decoder);
    }
    catch(e) {
      print('Error: $e');
      return null;
    }
  }


}