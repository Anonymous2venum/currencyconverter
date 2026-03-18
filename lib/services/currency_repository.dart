import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_client.dart';

class CurrencyRepository {
  late final ApiClient _apiClient;
  static const String _cacheKey = 'cached_rates';

  CurrencyRepository() {
    final dio = Dio();
    _apiClient = ApiClient(dio);
  }

  Future<Map<String, dynamic>> fetchRates(String baseCurrency) async {
    final prefs = await SharedPreferences.getInstance();

    try {
      // 1. Try fetching live rates via Retrofit
      final response = await _apiClient.getLatestRates(baseCurrency);
      
      // 2. Cache the successful response for offline use
      await prefs.setString('${_cacheKey}_$baseCurrency', json.encode(response));
      
      return response['rates'] as Map<String, dynamic>;
    } catch (e) {
      // 3. If network fails (e.g., DioException), load from cache
      final cachedData = prefs.getString('${_cacheKey}_$baseCurrency');
      if (cachedData != null) {
        final data = json.decode(cachedData);
        return data['rates'] as Map<String, dynamic>;
      }
      // 4. If no network and no cache, throw error
      throw Exception('No internet connection and no cached data available.');
    }
  }
}