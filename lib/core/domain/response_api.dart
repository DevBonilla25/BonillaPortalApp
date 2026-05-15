import 'dart:convert';

ResponseApi responseApiFromJson(String str) =>
    ResponseApi.fromJson(json.decode(str));

String responseApiToJson(ResponseApi data) => json.encode(data.toJson());

class ResponseApi {
  String? title;
  int? status;
  String? detail;
  dynamic data;

  ResponseApi({
    this.title,
    this.data,
    this.detail,
    this.status,
  });

  ResponseApi.fromJson(Map<String, dynamic> json) {
    title = json["title"];
    detail = json['detail'];
    status = json['status'];

    try {
      data = json['data'];
    } catch (e) {
      print('Exception data $e');
    }
  }

  Map<String, dynamic> toJson() => {
        "title": title,
        "detail": detail,
        "status": status,
        "data": data,
      };
}
