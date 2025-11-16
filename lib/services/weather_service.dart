import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/weather_model.dart';
import '../utils/index_converter.dart';

class WeatherService {
  static const String _baseUrl = 'https://api.open-meteo.com/v1';
  static const String _cacheKey = 'weather_cache';
  static const String _cacheTimeKey = 'cache_time';
  static const int _cacheValidityMinutes = 30;

  Future<Weather?> getCurrentWeather(
    String index, {
    bool forceFresh = false,
  }) async {
    try {
      // Convert index to coordinates
      final coords = IndexConverter.convert(index);
      final lat = coords['lat']!;
      final lon = coords['lon']!;

      // If not forcing fresh data, return cached data if available (ignore expiry)
      if (!forceFresh) {
        final cachedWeather = await _getCachedWeather(ignoreExpiry: true);
        if (cachedWeather != null) {
          print('Returning cached weather (ignoring expiry)'); // Debug
          return cachedWeather;
        }
      }

      // Make API call using assignment specification
      final url = Uri.parse(
        '$_baseUrl/forecast?latitude=$lat&longitude=$lon&current_weather=true',
      );

      final response = await http
          .get(url)
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw SocketException('Request timed out');
            },
          );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final weather = Weather.fromJson(data, 0);

        // Cache the result
        await _cacheWeather(weather);

        return weather;
      } else {
        throw Exception('Failed to load weather data: ${response.statusCode}');
      }
    } on SocketException catch (e) {
      // When forcing fresh data, always throw to indicate network error
      if (forceFresh) {
        throw SocketException('No internet connection: ${e.message}');
      }
      // Return cached data if available during network error
      final cachedWeather = await _getCachedWeather(ignoreExpiry: true);
      if (cachedWeather != null) {
        return cachedWeather;
      }
      throw SocketException(
        'No internet connection and no cached data available',
      );
    } catch (e) {
      // When forcing fresh data, always throw to indicate error
      if (forceFresh) {
        throw Exception('Error fetching weather: $e');
      }
      // Try cached data on any error
      final cachedWeather = await _getCachedWeather(ignoreExpiry: true);
      if (cachedWeather != null) {
        return cachedWeather;
      }
      throw Exception('Error fetching weather: $e');
    }
  }

  Future<WeatherForecast?> getWeatherForecast(String index) async {
    try {
      final coords = IndexConverter.convert(index);
      final lat = coords['lat']!;
      final lon = coords['lon']!;

      final url = Uri.parse(
        '$_baseUrl/forecast?latitude=$lat&longitude=$lon&hourly=temperature_2m,relative_humidity_2m,wind_speed_10m,weather_code&daily=temperature_2m_max,wind_speed_10m_max,weather_code&timezone=auto',
      );

      final response = await http
          .get(url)
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () {
              throw Exception('Request timed out');
            },
          );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return WeatherForecast.fromJson(data);
      } else {
        throw Exception('Failed to load forecast data: ${response.statusCode}');
      }
    } on SocketException {
      throw Exception('No internet connection');
    } catch (e) {
      throw Exception('Error fetching forecast: $e');
    }
  }

  Future<Weather?> _getCachedWeather({bool ignoreExpiry = false}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedData = prefs.getString(_cacheKey);
      final cacheTime = prefs.getInt(_cacheTimeKey);

      if (cachedData != null && cacheTime != null) {
        if (ignoreExpiry || _isCacheValid(cacheTime)) {
          final data = json.decode(cachedData);
          return Weather(
            temperature: data['temperature'],
            humidity: data['humidity'],
            windSpeed: data['windSpeed'],
            description: data['description'],
            icon: data['icon'],
            dateTime: DateTime.parse(data['dateTime']),
            weatherCode: data['weatherCode'] ?? 0,
          );
        }
      }
    } catch (e) {
      // If cache is corrupted, clear it
      await _clearCache();
    }
    return null;
  }

  Future<void> _cacheWeather(Weather weather) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final weatherData = {
        'temperature': weather.temperature,
        'humidity': weather.humidity,
        'windSpeed': weather.windSpeed,
        'description': weather.description,
        'icon': weather.icon,
        'dateTime': weather.dateTime.toIso8601String(),
        'weatherCode': weather.weatherCode,
      };

      await prefs.setString(_cacheKey, json.encode(weatherData));
      await prefs.setInt(_cacheTimeKey, DateTime.now().millisecondsSinceEpoch);
    } catch (e) {
      // Silent fail for caching errors
    }
  }

  bool _isCacheValid(int cacheTime) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final cacheAge = now - cacheTime;
    return cacheAge < (_cacheValidityMinutes * 60 * 1000);
  }

  Future<void> _clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_cacheKey);
      await prefs.remove(_cacheTimeKey);
    } catch (e) {
      // Silent fail
    }
  }

  Future<void> clearAllCache() async {
    await _clearCache();
  }

  Future<bool> hasCachedData() async {
    final cachedWeather = await _getCachedWeather(ignoreExpiry: true);
    return cachedWeather != null;
  }

  Future<bool> isUsingCachedData(String index) async {
    try {
      // Try to make a fresh call
      await getCurrentWeather(index, forceFresh: true);
      return false; // Successfully got fresh data
    } catch (e) {
      // If fresh call fails, check if we have cached data
      return await hasCachedData();
    }
  }
}
