import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_gaslighting/data/model/weather_model.dart';

void main() {
  group('WeatherModel Test', () {
    // 가짜 데이터 (Mock Data)
    final jsonMap = {
      'latitude': 37.5,
      'longitude': 127.0,
      'generationtime_ms': 1.23,
      'utc_offset_seconds': 32400,
      'timezone': 'Asia/Seoul',
      'timezone_abbreviation': 'KST',
      'elevation': 30.0,
      'current_weather': {
        'temperature': 20.5,
        'windspeed': 5.5,
        'winddirection': 180.0,
        'weathercode': 1,
        'is_day': 1,
        'time': '2023-10-27T10:00',
      },
    };

    test('fromJson이 정상적으로 WeatherModel 객체를 생성해야 한다', () {
      final model = WeatherModel.fromJson(jsonMap);

      expect(model.latitude, 37.5);
      expect(model.longitude, 127.0);
      expect(model.timezone, 'Asia/Seoul');
      expect(model.currentWeather.temperature, 20.5);
    });

    test('toJson이 정상적으로 Map 데이터를 반환해야 한다', () {
      final model = WeatherModel.fromJson(jsonMap);
      final json = model.toJson();

      expect(json['latitude'], 37.5);
      expect(json['timezone'], 'Asia/Seoul');
      expect(json['current_weather']['temperature'], 20.5);
    });

    test('copyWith가 값을 정상적으로 변경해야 한다', () {
      final model = WeatherModel.fromJson(jsonMap);
      final newModel = model.copyWith(latitude: 40.0, timezone: 'UTC');

      expect(newModel.latitude, 40.0);
      expect(newModel.timezone, 'UTC');
      expect(newModel.longitude, 127.0); // 변경되지 않은 값은 그대로여야 함
    });
  });

  group('CurrentWeather Test', () {
    final jsonMap = {
      'temperature': 15.0,
      'windspeed': 10.0,
      'winddirection': 90.0,
      'weathercode': 2,
      'is_day': 0,
      'time': '2023-10-27T22:00',
    };

    test('fromJson이 정상적으로 CurrentWeather 객체를 생성해야 한다', () {
      final weather = CurrentWeather.fromJson(jsonMap);

      expect(weather.temperature, 15.0);
      expect(weather.isDay, 0);
    });

    test('toJson이 정상적으로 Map 데이터를 반환해야 한다', () {
      final weather = CurrentWeather.fromJson(jsonMap);
      final json = weather.toJson();

      expect(json['temperature'], 15.0);
      expect(json['windspeed'], 10.0);
    });
  });
}
