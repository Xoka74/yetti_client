import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:talker_dio_logger/talker_dio_logger.dart';

@module
abstract class NetworkModule {
  @singleton
  Dio dio(List<Interceptor> interceptors) => Dio()..interceptors.addAll(interceptors);

  @singleton
  List<Interceptor> get interceptors => [
    if (kDebugMode) TalkerDioLogger(),
  ];
}
