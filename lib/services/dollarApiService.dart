import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import 'dioClient.dart';

class DollarApiService {
  final Dio _dio = DioClient.getDio();
  Future<double> getDollarCourse() async {
    try {
      print("DEBUG: Starting API call to fx.kg...");
      final response = await _dio.get(
        '/api/v1/average',
        options: Options(
          headers: {
            'Authorization' :
            "Bearer myKey",
          },
        ),
      );

      print("DEBUG: API Response received: ${response.data}");
      var rawValue = response.data['buy_usd'] ?? response.data['average_buy'];
      if (rawValue != null) {
        return double.parse(rawValue.toString()) ?? 0.0;
      } else { throw Exception("USD key not found in response");}
    } on DioException catch (e) {
      print ("Network Error: ${e.message}");
      print ("Status Code: ${e.response?.statusCode}");
      print ("Error Data: ${e.response?.data}");
      rethrow;
    } catch (e) {
      print("Parsing Error ${e}");
      rethrow;
    }
  }
}