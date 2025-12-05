import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

const String openWeatherApiKey = 'b9f8d4026611fc6f7a6fbe836c3c9180';


const String baseUrl = 'https://api.openweathermap.org/data/2.5/weather';

class Weather {
  final String cityName;
  final double temperature;
  final double feelsLike;
  final double humidity;
  final double windSpeed;
  final String description;
  final String iconCode;
  final int sunrise;
  final int sunset;
  final int timezone;

  Weather({
    required this.cityName,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.description,
    required this.iconCode,
    required this.sunrise,
    required this.sunset,
    required this.timezone,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      cityName: json['name'],
      temperature: (json['main']['temp'] as num).toDouble(),
      feelsLike: (json['main']['feels_like'] as num).toDouble(),
      humidity: (json['main']['humidity'] as num).toDouble(),
      windSpeed: (json['wind']['speed'] as num).toDouble(),
      description: json['weather'][0]['description'],
      iconCode: json['weather'][0]['icon'],
      sunrise: json['sys']['sunrise'],
      sunset: json['sys']['sunset'],
      timezone: json['timezone'],
    );
  }
}

class WeatherService {
  Future<Weather> fetchWeather(String city, bool isMetric) async {
    final units = isMetric ? 'metric' : 'imperial';
    final url = Uri.parse('$baseUrl?q=$city&units=$units&appid=$openWeatherApiKey');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        return Weather.fromJson(jsonDecode(response.body));
      } else if (response.statusCode == 404) {
        throw Exception('المدينة غير موجودة');
      } else if (response.statusCode == 401) {
        throw Exception('مفتاح API غير صحيح');
      } else {
        throw Exception('فشل في تحميل الطقس');
      }
    } catch (e) {
      throw Exception('مشكلة في النت أو الاسم');
    }
  }
}


class AppStateProvider with ChangeNotifier {
  bool _isMetric = true;
  List<String> _favorites = [];
  final SharedPreferences _prefs;

  AppStateProvider(this._prefs) {
    _loadFromPrefs();
  }

  bool get isMetric => _isMetric;
  List<String> get favorites => _favorites;

  void _loadFromPrefs() {
    _isMetric = _prefs.getBool('isMetric') ?? true;
    _favorites = _prefs.getStringList('favorites') ?? [];
    notifyListeners();
  }

  Future<void> toggleUnit() async {
    _isMetric = !_isMetric;
    await _prefs.setBool('isMetric', _isMetric);
    notifyListeners();
  }

  Future<void> addFavorite(String city) async {
    if (!_favorites.contains(city)) {
      _favorites.add(city);
      await _prefs.setStringList('favorites', _favorites);
      notifyListeners();
    }
  }

  Future<void> removeFavorite(String city) async {
    _favorites.remove(city);
    await _prefs.setStringList('favorites', _favorites);
    notifyListeners();
  }

  bool isFavorite(String city) {
    return _favorites.contains(city);
  }
}

class WeatherProvider with ChangeNotifier {
  Weather? _currentWeather;
  bool _isLoading = false;
  String? _errorMessage;
  final WeatherService _service = WeatherService();

  Weather? get currentWeather => _currentWeather;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> getWeather(String city, bool isMetric) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentWeather = await _service.fetchWeather(city, isMetric);
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _currentWeather = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppStateProvider(prefs)),
        ChangeNotifierProvider(create: (_) => WeatherProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'تطبيق الطقس',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        appBarTheme: const AppBarTheme(centerTitle: true),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _controller = TextEditingController();

  void _searchWeather() {
    if (_controller.text.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => WeatherDetailsScreen(cityName: _controller.text),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('بحث الطقس'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_outlined, size: 100, color: Colors.blue),
            const SizedBox(height: 20),
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'اكتب اسم المدينة (مثلاً: Cairo)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                suffixIcon: IconButton(icon: const Icon(Icons.search), onPressed: _searchWeather),
              ),
              onSubmitted: (_) => _searchWeather(),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _searchWeather,
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
              child: const Text('بحث'),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const FavoritesScreen()));
              },
              icon: const Icon(Icons.favorite),
              label: const Text('المدن المفضلة'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
            ),
          ],
        ),
      ),
    );
  }
}

class WeatherDetailsScreen extends StatefulWidget {
  final String cityName;
  const WeatherDetailsScreen({super.key, required this.cityName});

  @override
  State<WeatherDetailsScreen> createState() => _WeatherDetailsScreenState();
}

class _WeatherDetailsScreenState extends State<WeatherDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final isMetric = Provider.of<AppStateProvider>(context, listen: false).isMetric;
      Provider.of<WeatherProvider>(context, listen: false).getWeather(widget.cityName, isMetric);
    });
  }

  String _formatTime(int timestamp, int timezoneOffset) {
    final date = DateTime.fromMillisecondsSinceEpoch((timestamp + timezoneOffset) * 1000, isUtc: true);
    return DateFormat('hh:mm a').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppStateProvider>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.cityName),
        actions: [
          Consumer<WeatherProvider>(
            builder: (context, weatherProv, child) {
              if (weatherProv.currentWeather == null) return const SizedBox();
              final isFav = appState.isFavorite(weatherProv.currentWeather!.cityName);
              return IconButton(
                icon: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: isFav ? Colors.red : null),
                onPressed: () {
                  if (isFav) {
                    appState.removeFavorite(weatherProv.currentWeather!.cityName);
                  } else {
                    appState.addFavorite(weatherProv.currentWeather!.cityName);
                  }
                },
              );
            },
          )
        ],
      ),
      body: Consumer<WeatherProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) return const Center(child: CircularProgressIndicator());
          if (provider.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 60, color: Colors.red),
                  Text(provider.errorMessage!),
                  ElevatedButton(
                    onPressed: () => provider.getWeather(widget.cityName, appState.isMetric),
                    child: const Text('إعادة المحاولة'),
                  )
                ],
              ),
            );
          }
          if (provider.currentWeather == null) return const Center(child: Text('لا توجد بيانات'));

          final w = provider.currentWeather!;
          final unitSymbol = appState.isMetric ? '°C' : '°F';
          final speedUnit = appState.isMetric ? 'm/s' : 'mph';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Image.network('https://openweathermap.org/img/wn/${w.iconCode}@4x.png', errorBuilder: (_,__,___)=> const Icon(Icons.error)),
                Text('${w.temperature.toStringAsFixed(1)}$unitSymbol', style: const TextStyle(fontSize: 64, fontWeight: FontWeight.bold)),
                Text(w.description.toUpperCase(), style: const TextStyle(fontSize: 20)),
                const SizedBox(height: 30),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  childAspectRatio: 2.5,
                  children: [
                    _buildCard(Icons.thermostat, 'الإحساس', '${w.feelsLike.toStringAsFixed(1)}$unitSymbol'),
                    _buildCard(Icons.water_drop, 'الرطوبة', '${w.humidity.toStringAsFixed(0)}%'),
                    _buildCard(Icons.air, 'الرياح', '${w.windSpeed}$speedUnit'),
                    _buildCard(Icons.access_time, 'الوقت المحلي', _formatTime(DateTime.now().millisecondsSinceEpoch ~/ 1000, w.timezone)),
                    _buildCard(Icons.wb_sunny, 'الشروق', _formatTime(w.sunrise, 0)),
                    _buildCard(Icons.wb_twilight, 'الغروب', _formatTime(w.sunset, 0)),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCard(IconData icon, String title, String value) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            Icon(icon, color: Colors.grey),
            const SizedBox(width: 8),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 12)),
                Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            )
          ],
        ),
      ),
    );
  }
}

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = Provider.of<AppStateProvider>(context).favorites;
    return Scaffold(
      appBar: AppBar(title: const Text('المفضلة')),
      body: favorites.isEmpty
          ? const Center(child: Text('مفيش مدن مفضلة لسه'))
          : ListView.builder(
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final city = favorites[index];
                return ListTile(
                  title: Text(city),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => WeatherDetailsScreen(cityName: city))),
                );
              },
            ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppStateProvider>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('وحدة القياس'),
            subtitle: Text(appState.isMetric ? 'درجة مئوية (°C)' : 'فهرنهايت (°F)'),
            value: appState.isMetric,
            onChanged: (val) => appState.toggleUnit(),
          )
        ],
      ),
    );
  }
}