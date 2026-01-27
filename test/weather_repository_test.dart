import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:flutter_gaslighting/data/repository/weather_repository.dart';
import 'package:flutter_gaslighting/data/model/weather_model.dart';
import 'weather_repository_test.mocks.dart';

@GenerateMocks([http.Client])
void main() {
  group('WeatherRepository', () {
    late WeatherRepositoryImpl weatherRepository;
    late MockClient mockClient;

    setUp(() {
      mockClient = MockClient();
      weatherRepository = WeatherRepositoryImpl(client: mockClient);
    });

    test('getWeather returns WeatherModel when call is successful', () async {
      // Arrange
      const latitude = 37.57;
      const longitude = 126.98;
      final uri = Uri.parse(
        'https://api.open-meteo.com/v1/forecast?latitude=$latitude&longitude=$longitude&current_weather=true',
      );

      const jsonResponse = """
      {
        "latitude": 37.57,
        "longitude": 126.98,
        "generationtime_ms": 0.05,
        "utc_offset_seconds": 0,
        "timezone": "GMT",
        "timezone_abbreviation": "GMT",
        "elevation": 37.0,
        "current_weather": {
          "temperature": 15.0,
          "windspeed": 10.0,
          "winddirection": 180.0,
          "weathercode": 0,
          "is_day": 1,
          "time": "2023-01-01T00:00"
        }
      }
      """;

      when(
        mockClient.get(uri),
      ).thenAnswer((_) async => http.Response(jsonResponse, 200));

      // Act
      final result = await weatherRepository.getWeather(
        latitude: latitude,
        longitude: longitude,
      );

      // Assert
      expect(result, isA<WeatherModel>());
      expect(result.currentWeather.temperature, 15.0);
      verify(mockClient.get(uri));
    });

    test('getWeather throws Exception when call fails', () async {
      // Arrange
      const latitude = 37.57;
      const longitude = 126.98;
      final uri = Uri.parse(
        'https://api.open-meteo.com/v1/forecast?latitude=$latitude&longitude=$longitude&current_weather=true',
      );

      when(
        mockClient.get(uri),
      ).thenAnswer((_) async => http.Response('Not Found', 404));

      // Act & Assert
      expect(
        weatherRepository.getWeather(latitude: latitude, longitude: longitude),
        throwsException,
      );
    });
  });
}
