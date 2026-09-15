import 'dart:convert';

import 'package:dio/dio.dart';

ResponseApi<dynamic> responseApiFromJson(String str) =>
    ResponseApi<dynamic>.fromJson(json.decode(str));

String responseApiToJson(ResponseApi<dynamic> data) =>
    json.encode(data.toJson());

class ResponseApi<T> {
  bool? success;
  String? message;
  String? code;
  String? title;
  int? status;
  String? detail;
  T? data;

  ResponseApi({
    this.title,
    this.success,
    this.message,
    this.code,
    this.data,
    this.detail,
    this.status,
  });

  factory ResponseApi.from(dynamic value) {
    // Compatibilidad temporal con endpoints de listado aún no envueltos.
    if (value is List) {
      return ResponseApi<T>(success: true, message: '', data: value as T?);
    }
    if (value is! Map) {
      throw const ApiException('La respuesta del servidor no es válida.');
    }
    return ResponseApi<T>.fromJson(Map<String, dynamic>.from(value));
  }

  ResponseApi.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    code = json['code'];
    title = json["title"];
    detail = json['message'] ?? json['detail'];
    status = json['status'];

    try {
      data = json['data'] as T?;
    } catch (e) {
      print('Exception data $e');
    }
  }

  Map<String, dynamic> toJson() => {
    "title": title,
    "success": success,
    "message": message,
    "code": code,
    "detail": detail,
    "status": status,
    "data": data,
  };
}

class ApiException implements Exception {
  const ApiException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}

ResponseApi<dynamic> readResponse(dynamic value) {
  final response = ResponseApi<dynamic>.from(value);
  if (response.success != true) {
    throw ApiException(
      response.message == null || response.message!.isEmpty
          ? 'No se pudo completar la operación. Inténtalo nuevamente.'
          : response.message!,
      code: response.code,
    );
  }
  return response;
}

ApiException apiExceptionFromDio(DioException error) {
  final body = error.response?.data;
  if (body is Map) {
    final json = Map<String, dynamic>.from(body);
    final message = json['message']?.toString();
    if (message != null && message.isNotEmpty) {
      return ApiException(message, code: json['code']?.toString());
    }
  }
  return const ApiException(
    'No se pudo completar la operación. Inténtalo nuevamente.',
  );
}
