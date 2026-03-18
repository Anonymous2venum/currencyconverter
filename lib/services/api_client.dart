import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'api_client.g.dart'; 

// Swapped to a new, unblocked ExchangeRate API
@RestApi(baseUrl: "https://open.er-api.com/v6")
abstract class ApiClient {
  factory ApiClient(Dio dio, {String baseUrl}) = _ApiClient;

  // This API uses the format /latest/USD instead of /latest?from=USD
  @GET("/latest/{base}")
  Future<dynamic> getLatestRates(@Path("base") String baseCurrency);
}