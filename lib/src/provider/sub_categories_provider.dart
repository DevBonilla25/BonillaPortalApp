import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:bonilla_portal/src/api/environment.dart';
import 'package:bonilla_portal/src/models/response_api.dart';
import 'package:bonilla_portal/src/models/sub_category.dart';
import 'package:bonilla_portal/src/models/user.dart';
import 'package:http/http.dart' as http;


class SubCategoriesProvider {

  final String _url = Environment.apiBonillaPortal;
  final String _api = '/api/sub_categories';
  BuildContext? context;
  User? sessionUser;

  Future<void> init(BuildContext? context, User? sessionUser) async {
    this.context = context;
    this.sessionUser = sessionUser;
  }

  Future<List<SubCategory>> getBySubCategory(String idCategory) async {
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
      SubCategory subCategory = SubCategory.fromJsonList(data);
      return subCategory.toList ?? <SubCategory>[];
    }
    catch (e) {
      print('Error: $e');
      return [];
    }
  }



  Future<List<SubCategory>> getAll() async {
    try{
      Uri url = Uri.http(_url, '$_api/getAll');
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
      final data = json.decode(response.body); // SUBCATEGORIAS
      SubCategory subCategory = SubCategory.fromJsonList(data);
      return subCategory.toList ?? <SubCategory>[];
    }
    catch (e) {
      print('Error: $e');
      return [];
    }
  }

  Future<ResponseApi> create(SubCategory subCategory) async {
    try {
      Uri url = Uri.http(_url, '$_api/create');
      String bodyParams = json.encode(subCategory);
      final request = http.MultipartRequest('POST', url);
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
      return ResponseApi(title: 'Error', detail: e.toString(), status: 500);
    }
  }

}