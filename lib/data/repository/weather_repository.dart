import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/weather_model.dart';

abstract class WeatherRepository {
  Future<WeatherModel> getWeather({
    required double latitude,
    required double longitude,
  });
}

class WeatherRepositoryImpl implements WeatherRepository {
  final http.Client client;

  WeatherRepositoryImpl({http.Client? client})
    : client = client ?? http.Client();

  @override
  Future<WeatherModel> getWeather({
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.parse(
      'https://api.open-meteo.com/v1/forecast?latitude=$latitude&longitude=$longitude&current_weather=true',
    );

    try {
      final response = await client.get(uri);

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonBody = jsonDecode(response.body);
        return WeatherModel.fromJson(jsonBody);
      } else {
        throw Exception(
          'Failed to load weather data: statusCode ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Failed to load weather data: $e');
    }
  }
}
