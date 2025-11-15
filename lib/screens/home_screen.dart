import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';
import '../utils/index_converter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WeatherService _weatherService = WeatherService();
  final TextEditingController _indexController = TextEditingController();
  
  Weather? _currentWeather;
  bool _isLoading = false;
  String? _error;
  String? _lastRequestUrl;
  DateTime? _lastUpdateTime;
  bool _isCachedData = false;
  double? _latitude;
  double? _longitude;

  @override
  void initState() {
    super.initState();
    // Pre-fill with your index as per assignment
    _indexController.text = "224245H";
    // Initialize coordinates on load
    _updateCoordinates();
  }

  void _updateCoordinates() {
    final coords = IndexConverter.convert(_indexController.text);
    setState(() {
      _latitude = coords['lat'];
      _longitude = coords['lon'];
    });
  }

  Future<void> _fetchWeather() async {
    if (_indexController.text.isEmpty) return;
    
    setState(() {
      _isLoading = true;
      _error = null;
      _isCachedData = false;
    });

    try {
      _updateCoordinates();
      
      // Create the exact request URL for display
      _lastRequestUrl = 'https://api.open-meteo.com/v1/forecast?latitude=${_latitude!.toStringAsFixed(2)}&longitude=${_longitude!.toStringAsFixed(2)}&current_weather=true';
      
      // Try to get fresh data first
      final weather = await _weatherService.getCurrentWeather(_indexController.text, forceFresh: true);
      
      setState(() {
        _currentWeather = weather;
        _lastUpdateTime = DateTime.now();
        _isCachedData = false;
        _isLoading = false;
      });
    } catch (e) {
      // Check if we can use cached data
      final hasCached = await _weatherService.hasCachedData();
      
      if (hasCached) {
        try {
          final cachedWeather = await _weatherService.getCurrentWeather(_indexController.text);
          setState(() {
            _currentWeather = cachedWeather;
            _isCachedData = true;
            _error = "Using cached data (no internet connection)";
            _isLoading = false;
          });
        } catch (_) {
          setState(() {
            _error = "Network error: Unable to fetch weather data and cache is corrupted";
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _error = "Network error: No internet connection and no cached data available";
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _indexController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'Weather Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Index Input Section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Student Index',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _indexController,
                      decoration: const InputDecoration(
                        hintText: 'Enter your index (e.g., 224245H)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person),
                      ),
                      onChanged: (_) => _updateCoordinates(),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Index: ${_indexController.text}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Coordinates Display
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Computed Coordinates',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Formula: lat = 5 + (first2digits/10), lon = 79 + (next2digits/10)',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600], fontFamily: 'monospace'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Latitude:', style: TextStyle(color: Colors.grey)),
                              Text(
                                '${_latitude?.toStringAsFixed(2) ?? '0.00'}°',
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Longitude:', style: TextStyle(color: Colors.grey)),
                              Text(
                                '${_longitude?.toStringAsFixed(2) ?? '0.00'}°',
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Fetch Weather Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _fetchWeather,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[700],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading 
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        ),
                        SizedBox(width: 12),
                        Text('Loading...'),
                      ],
                    )
                  : const Text('Fetch Weather', style: TextStyle(fontSize: 16)),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Weather Results
            if (_error != null) 
              Card(
                color: _isCachedData ? Colors.orange[50] : Colors.red[50],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _isCachedData ? Icons.cloud_off : Icons.error, 
                            color: _isCachedData ? Colors.orange[700] : Colors.red[700]
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _isCachedData ? 'Offline Mode' : 'Error',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: _isCachedData ? Colors.orange[700] : Colors.red[700],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(_error!),
                    ],
                  ),
                ),
              ),
            
            if (_currentWeather != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Weather Data',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const Spacer(),
                          if (_isCachedData)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.orange[100],
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.orange[300]!),
                              ),
                              child: Text(
                                '(cached)',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.orange[800],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      // Weather Info
                      Row(
                        children: [
                          Text(
                            _currentWeather!.icon,
                            style: const TextStyle(fontSize: 48),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${_currentWeather!.temperature.toStringAsFixed(1)}°C',
                                  style: const TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Wind Speed: ${_currentWeather!.windSpeed.toStringAsFixed(1)} km/h',
                                  style: const TextStyle(fontSize: 16),
                                ),
                                Text(
                                  'Weather Code: ${_currentWeather!.weatherCode}',
                                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      
                      if (_lastUpdateTime != null) ...[
                        const SizedBox(height: 16),
                        const Divider(),
                        Text(
                          'Last updated: ${_formatDateTime(_lastUpdateTime!)}',
                          style: const TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            
            // Request URL Display
            if (_lastRequestUrl != null) 
              Card(
                color: Colors.grey[50],
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Request URL:',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      SelectableText(
                        _lastRequestUrl!,
                        style: const TextStyle(fontSize: 10, fontFamily: 'monospace'),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}:${dateTime.second.toString().padLeft(2, '0')}';
  }
}