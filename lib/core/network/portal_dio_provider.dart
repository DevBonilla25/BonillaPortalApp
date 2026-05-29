import 'package:dio/dio.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';



import 'package:bonilla_portal/core/network/environment.dart';



/// Cliente HTTP del portal Bonilla (pallets, transferencias).

final portalDioProvider = Provider<Dio>((ref) {

  final dio = Dio(

    BaseOptions(

      baseUrl: Environment.apiBonillaPortal,

      connectTimeout: const Duration(seconds: 30),

      receiveTimeout: const Duration(seconds: 30),

      validateStatus: (code) => code != null,

    ),

  );

  ref.onDispose(dio.close);

  return dio;

});


