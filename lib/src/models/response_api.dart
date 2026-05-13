import 'dart:convert';
import 'dart:core';

ResponseApi responseApiFromJson(String str) => ResponseApi.fromJson(json.decode(str));

String responseApiToJson(ResponseApi data) => json.encode(data.toJson());

class ResponseApi {

  /*
  String message;
  dynamic errors;
  bool succeced;
  dynamic data;
   */

  //String message;
  //bool succeced;
  //dynamic errors;
  String? title;
  int? status;
  String? detail;
  dynamic data;


  ResponseApi({
    //this.message,
    //this.succeced,
    //this.errors,
    this.title,
    this.data,
    this.detail,
    this.status
  });

  ResponseApi.fromJson(Map<String, dynamic> json) {

    //message = json["message"];
    //succeced = json["succeced"];
    title = json["title"];
    detail = json['detail'];
    status = json['status'];

    /*
    try {
      errors = json['errors'];
    } catch(e) {
      print('Exception data $e');
    }

     */

    try {
      data = json['data'];
    } catch(e) {
      print('Exception data $e');
    }


  }

  Map<String, dynamic> toJson() => {
    //"message": message,
    //"errors": errors,
    //"succeced": succeced,
    "title": title,
    "detail": detail,
    "status": status,
    "data": data,
  };

}
