class Weather {
  final double temperature;
  final double humidity;
  final double windSpeed;
  final String description;
  final String icon;
  final DateTime dateTime;
  final int weatherCode; // Raw weather code for assignment

  Weather({
    required this.temperature,
    required this.humidity,
    required this.windSpeed,
    required this.description,
    required this.icon,
    required this.dateTime,
    required this.weatherCode,
  });

  factory Weather.fromJson(Map<String, dynamic> json, int index) {
    final currentWeather = json['current_weather'];
    final weatherCode = currentWeather['weathercode'] ?? 0;
    
    return Weather(
      temperature: (currentWeather['temperature'] ?? 0.0).toDouble(),
      humidity: 0.0, // Not available in current_weather endpoint
      windSpeed: (currentWeather['windspeed'] ?? 0.0).toDouble(),
      description: _getWeatherDescription(weatherCode),
      icon: _getWeatherIcon(weatherCode),
      dateTime: DateTime.parse(currentWeather['time'] ?? DateTime.now().toIso8601String()),
      weatherCode: weatherCode,
    );
  }

  static String _getWeatherDescription(int code) {
    switch (code) {
      case 0:
        return 'Clear sky';
      case 1:
      case 2:
      case 3:
        return 'Partly cloudy';
      case 45:
      case 48:
        return 'Fog';
      case 51:
      case 53:
      case 55:
        return 'Drizzle';
      case 61:
      case 63:
      case 65:
        return 'Rain';
      case 71:
      case 73:
      case 75:
        return 'Snow';
      case 95:
        return 'Thunderstorm';
      default:
        return 'Unknown';
    }
  }

  static String _getWeatherIcon(int code) {
    switch (code) {
      case 0:
        return '☀️';
      case 1:
      case 2:
      case 3:
        return '⛅';
      case 45:
      case 48:
        return '🌫️';
      case 51:
      case 53:
      case 55:
        return '🌦️';
      case 61:
      case 63:
      case 65:
        return '🌧️';
      case 71:
      case 73:
      case 75:
        return '❄️';
      case 95:
        return '⛈️';
      default:
        return '❓';
    }
  }
}

class WeatherForecast {
  final List<Weather> hourlyForecast;
  final List<Weather> dailyForecast;

  WeatherForecast({
    required this.hourlyForecast,
    required this.dailyForecast,
  });

  factory WeatherForecast.fromJson(Map<String, dynamic> json) {
    final hourly = json['hourly'];
    final daily = json['daily'];
    
    List<Weather> hourlyList = [];
    List<Weather> dailyList = [];

    if (hourly != null && hourly['time'] != null) {
      for (int i = 0; i < (hourly['time'] as List).length && i < 24; i++) {
        final weatherCode = hourly['weather_code'][i] ?? 0;
        hourlyList.add(Weather(
          temperature: (hourly['temperature_2m'][i] ?? 0.0).toDouble(),
          humidity: (hourly['relative_humidity_2m'][i] ?? 0.0).toDouble(),
          windSpeed: (hourly['wind_speed_10m'][i] ?? 0.0).toDouble(),
          description: Weather._getWeatherDescription(weatherCode),
          icon: Weather._getWeatherIcon(weatherCode),
          dateTime: DateTime.parse(hourly['time'][i]),
          weatherCode: weatherCode,
        ));
      }
    }

    if (daily != null && daily['time'] != null) {
      for (int i = 0; i < (daily['time'] as List).length && i < 7; i++) {
        final weatherCode = daily['weather_code'][i] ?? 0;
        dailyList.add(Weather(
          temperature: (daily['temperature_2m_max'][i] ?? 0.0).toDouble(),
          humidity: (daily['relative_humidity_2m'] != null ? daily['relative_humidity_2m'][i] ?? 0.0 : 0.0).toDouble(),
          windSpeed: (daily['wind_speed_10m_max'][i] ?? 0.0).toDouble(),
          description: Weather._getWeatherDescription(weatherCode),
          icon: Weather._getWeatherIcon(weatherCode),
          dateTime: DateTime.parse(daily['time'][i]),
          weatherCode: weatherCode,
        ));
      }
    }

    return WeatherForecast(
      hourlyForecast: hourlyList,
      dailyForecast: dailyList,
    );
  }
}