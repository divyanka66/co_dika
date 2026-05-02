import 'package:co_dika/dto/furniture_dto.dart';
import 'package:dio/dio.dart';
import '../network/logging_interceptor.dart';

class FurnitureRepository {
  final Dio _dio = Dio();

  // ✅ Sirf yahan URL change karo — baaki sab kaam karega
  static const String _baseUrl =
      'https://raw.githubusercontent.com/devsideal/mock-api/main/furniture/';

  FurnitureRepository() {
    _dio.interceptors.add(LoggingInterceptor());
    _dio.options.baseUrl = _baseUrl;
  }

  Future<List<FurnitureDto>> getFurnitureList() async {
    final response = await _dio.get('products.json');
    final List<dynamic> data = response.data as List<dynamic>;
    return data.map((e) => FurnitureDto.fromJson(e)).toList();
  }
}