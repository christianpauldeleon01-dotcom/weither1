import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// Weather Model
class WeatherModel {
  final String cityName;
  final String temperature;
  final String description;
  final String main;
  final String humidity;
  final String windSpeed;

  WeatherModel({
    required this.cityName,
    required this.temperature,
    required this.description,
    required this.main,
    required this.humidity,
    required this.windSpeed,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      cityName: json['name'],
      temperature: (json['main']['temp'] as num).round().toString(),
      description: json['weather'][0]['description'],
      main: json['weather'][0]['main'],
      humidity: json['main']['humidity'].toString(),
      windSpeed: (json['wind']['speed'] as num).round().toString(),
    );
  }
}

// Weather Service
class WeatherService {
  final String apiKey = '2ef700d6daa7c3d9c4afc7b8d6efe965'; // Replace with your OpenWeatherMap API key
  final String baseUrl = 'https://api.openweathermap.org/data/2.5/weather';

  Future<WeatherModel> fetchWeather(String city, String units) async {
    final response =
    await http.get(Uri.parse('$baseUrl?q=$city&appid=$apiKey&units=$units'));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return WeatherModel.fromJson(data);
    } else {
      throw Exception('Failed to load weather data');
    }
  }
}

// Main
void main() => runApp(const MyApp());

// App State
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isDarkMode = true;
  String _selectedColor = 'Default0';
  String _city = 'Arayat';
  bool _isMetric = false;

  Color _getColor(String name) {
    switch (name) {
      case 'Default0':
        return const Color(0xFF283978);
      case 'green':
        return const Color(0xFF27AE60);
      case 'blue':
        return const Color(0xFF3498DB);
      case 'yellow':
        return const Color(0xFFF1C40F);
      case 'default':
      default:
        return const Color(0xFF8E44AD);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoApp(
      debugShowCheckedModeBanner: false, // Removed debug banner
      theme: CupertinoThemeData(
          brightness: _isDarkMode ? Brightness.dark : Brightness.light),
      home: MainTabView(
        onDarkModeChanged: (value) => setState(() => _isDarkMode = value),
        isDarkMode: _isDarkMode,
        selectedColor: _selectedColor,
        getColor: _getColor,
        onColorChanged: (color) => setState(() => _selectedColor = color),
        city: _city,
        onCityChanged: (city) => setState(() => _city = city),
        isMetric: _isMetric,
        onMetricChanged: (value) => setState(() => _isMetric = value),
      ),
    );
  }
}

// Main Tab View
class MainTabView extends StatelessWidget {
  const MainTabView({
    super.key,
    required this.onDarkModeChanged,
    required this.isDarkMode,
    required this.selectedColor,
    required this.getColor,
    required this.onColorChanged,
    required this.city,
    required this.onCityChanged,
    required this.isMetric,
    required this.onMetricChanged,
  });

  final ValueChanged<bool> onDarkModeChanged;
  final bool isDarkMode;
  final String selectedColor;
  final Color Function(String) getColor;
  final ValueChanged<String> onColorChanged;
  final String city;
  final ValueChanged<String> onCityChanged;
  final bool isMetric;
  final ValueChanged<bool> onMetricChanged;

  @override
  Widget build(BuildContext context) {
    return CupertinoTabScaffold(
      tabBar: CupertinoTabBar(
        backgroundColor: isDarkMode ? const Color(0xFF1C1C1E) : CupertinoColors.white,
        activeColor: getColor(selectedColor),
        inactiveColor: CupertinoColors.systemGrey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.house_fill),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.settings),
            label: 'Settings',
          ),
        ],
      ),
      tabBuilder: (context, index) {
        switch (index) {
          case 0:
            return CupertinoTabView(
              key: ValueKey('$isDarkMode-$city-$selectedColor-$isMetric'),
              builder: (context) => WeatherHome(
                isDarkMode: isDarkMode,
                selectedColor: selectedColor,
                getColor: getColor,
                city: city,
                isMetric: isMetric,
              ),
            );
          case 1:
            return CupertinoTabView(
              key: ValueKey('$isDarkMode-$city-$selectedColor-$isMetric'),
              builder: (context) => SettingsPage(
                onDarkModeChanged: onDarkModeChanged,
                isDarkMode: isDarkMode,
                selectedColor: selectedColor,
                onColorChanged: onColorChanged,
                city: city,
                onCityChanged: onCityChanged,
                getColor: getColor,
                isMetric: isMetric,
                onMetricChanged: onMetricChanged,
              ),
            );
          default:
            return const SizedBox();
        }
      },
    );
  }
}

// Weather Home
class WeatherHome extends StatefulWidget {
  const WeatherHome({
    super.key,
    required this.isDarkMode,
    required this.selectedColor,
    required this.getColor,
    required this.city,
    required this.isMetric,
  });

  final bool isDarkMode;
  final String selectedColor;
  final Color Function(String) getColor;
  final String city;
  final bool isMetric;

  @override
  State<WeatherHome> createState() => _WeatherHomeState();
}

class _WeatherHomeState extends State<WeatherHome> {
  WeatherModel? weather;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchWeather();
  }

  @override
  void didUpdateWidget(WeatherHome oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.city != widget.city || oldWidget.isMetric != widget.isMetric) {
      _fetchWeather();
    }
  }

  Future<void> _fetchWeather() async {
    setState(() {
      isLoading = true;
    });
    try {
      final weatherService = WeatherService();
      final fetchedWeather = await weatherService.fetchWeather(
          widget.city, widget.isMetric ? 'imperial' : 'metric');
      setState(() {
        weather = fetchedWeather;
        isLoading = false;
      });
    } catch (_) {
      setState(() {
        isLoading = false;
      });

      showCupertinoDialog(
        context: context,
        builder: (context) => CupertinoAlertDialog(
          title: const Text('Invalid City'),
          content: const Text('Please enter a valid city name.'),
          actions: [
            CupertinoDialogAction(
              child: const Text('OK'),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      );
    }
  }

  IconData _getWeatherIcon(String main) {
    switch (main) {
      case 'Rain':
        return CupertinoIcons.cloud_rain;
      case 'Clear':
        return CupertinoIcons.sun_max;
      case 'Clouds':
        return CupertinoIcons.cloud;
      case 'Snow':
        return CupertinoIcons.snow;
      case 'Thunderstorm':
        return CupertinoIcons.cloud_bolt_rain;
      case 'Drizzle':
        return CupertinoIcons.cloud_drizzle;
      case 'Mist':
      case 'Fog':
        return CupertinoIcons.cloud_fog;
      default:
        return CupertinoIcons.cloud;
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: widget.isDarkMode ? CupertinoColors.black : CupertinoColors.white,
      child: SafeArea(
        child: isLoading
            ? const Center(child: CupertinoActivityIndicator())
            : Column(
          children: [
            const SizedBox(height: 40),
            Text(
              weather?.cityName ?? 'Unknown',
              style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w400,
                  color: widget.isDarkMode
                      ? CupertinoColors.white
                      : CupertinoColors.black),
            ),
            Text(
              '${weather?.temperature ?? 'N/A'}°${widget.isMetric ? 'F' : 'C'}',
              style: TextStyle(
                  fontSize: 56,
                  fontWeight: FontWeight.w300,
                  color: widget.isDarkMode
                      ? CupertinoColors.white
                      : CupertinoColors.black),
            ),
            Text(
              weather?.description ?? 'N/A',
              style: TextStyle(
                  fontSize: 32,
                  color: widget.isDarkMode
                      ? CupertinoColors.systemGrey2
                      : CupertinoColors.systemGrey),
            ),
            const SizedBox(height: 40),
            Icon(
              _getWeatherIcon(weather?.main ?? ''),
              size: 120,
              color: widget.getColor(widget.selectedColor),
            ),
            const SizedBox(height: 60),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Humidity: ${weather?.humidity ?? 'N/A'}%',
                    style: TextStyle(
                        fontSize: 18,
                        color: widget.isDarkMode
                            ? CupertinoColors.white
                            : CupertinoColors.black),
                  ),
                  Text(
                    'Wind Speed: ${weather?.windSpeed ?? 'N/A'} ${widget.isMetric ? 'mph' : 'm/s'}',
                    style: TextStyle(
                        fontSize: 18,
                        color: widget.isDarkMode
                            ? CupertinoColors.white
                            : CupertinoColors.black),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Settings Page
class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    required this.onDarkModeChanged,
    required this.isDarkMode,
    required this.selectedColor,
    required this.onColorChanged,
    required this.city,
    required this.onCityChanged,
    required this.getColor,
    required this.isMetric,
    required this.onMetricChanged,
  });

  final ValueChanged<bool> onDarkModeChanged;
  final bool isDarkMode;
  final String selectedColor;
  final ValueChanged<String> onColorChanged;
  final String city;
  final ValueChanged<String> onCityChanged;
  final Color Function(String) getColor;
  final bool isMetric;
  final ValueChanged<bool> onMetricChanged;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final TextEditingController _cityController = TextEditingController();

  Widget _buildColorOption(String name, Color color, BuildContext dialogContext) {
    return GestureDetector(
      onTap: () {
        widget.onColorChanged(name.toLowerCase());
        Navigator.pop(dialogContext);
      },
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  void _showCityDialog(BuildContext context) {
    _cityController.text = widget.city;
    showCupertinoDialog(
      context: context,
      builder: (BuildContext context) => CupertinoAlertDialog(
        title: const Text('City'),
        content: Padding(
          padding: const EdgeInsets.only(top: 10),
          child: CupertinoTextField(
            controller: _cityController,
            placeholder: 'Enter city name',
            style: const TextStyle(color: CupertinoColors.white),
            decoration: const BoxDecoration(
              color: CupertinoColors.black,
              borderRadius: BorderRadius.all(Radius.circular(5)),
            ),
          ),
        ),
        actions: <CupertinoDialogAction>[
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () {
              widget.onCityChanged(_cityController.text);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showCupertinoDialog(
      context: context,
      builder: (BuildContext context) => CupertinoAlertDialog(
        title: const Text('About'),
        content: const Text(
            'Members\nChristian Paul'),
        actions: <CupertinoDialogAction>[
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      child: SafeArea(
        child: Column(
          children: [
            CupertinoListSection.insetGrouped(
              children: [
                CupertinoListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: CupertinoColors.systemBlue,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: const Icon(CupertinoIcons.moon_fill,
                        size: 18, color: CupertinoColors.white),
                  ),
                  title: const Text('Dark Mode'),
                  trailing: CupertinoSwitch(
                    value: widget.isDarkMode,
                    onChanged: widget.onDarkModeChanged,
                  ),
                ),
                CupertinoListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: CupertinoColors.systemOrange,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(CupertinoIcons.thermometer,
                        size: 20, color: CupertinoColors.white),
                  ),
                  title: const Text('Metric System'),
                  trailing: CupertinoSwitch(
                    value: widget.isMetric,
                    onChanged: widget.onMetricChanged,
                  ),
                ),
                CupertinoListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: CupertinoColors.systemYellow,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(CupertinoIcons.color_filter,
                        size: 20, color: CupertinoColors.white),
                  ),
                  title: const Text('Color Theme'),
                  additionalInfo: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: widget.getColor(widget.selectedColor),
                      shape: BoxShape.circle,
                    ),
                  ),
                  trailing: Icon(CupertinoIcons.right_chevron,
                      color: widget.getColor(widget.selectedColor)),
                  onTap: () {
                    showCupertinoDialog(
                      context: context,
                      builder: (dialogContext) => CupertinoAlertDialog(
                        title: const Text('Color Theme'),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _buildColorOption(
                                    'Default0', const Color(0xFF283978), dialogContext),
                                _buildColorOption(
                                    'Blue', const Color(0xFF3498DB), dialogContext),
                                _buildColorOption(
                                    'Green', const Color(0xFF27AE60), dialogContext),
                                _buildColorOption(
                                    'Yellow', const Color(0xFFF1C40F), dialogContext),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                CupertinoListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: CupertinoColors.systemPink,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(CupertinoIcons.location_fill,
                        size: 20, color: CupertinoColors.white),
                  ),
                  title: const Text('Location'),
                  additionalInfo: Text(widget.city),
                  trailing: Icon(CupertinoIcons.right_chevron,
                      color: widget.getColor(widget.selectedColor)),
                  onTap: () => _showCityDialog(context),
                ),
              ],
            ),
            CupertinoListSection.insetGrouped(
              children: [
                CupertinoListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: CupertinoColors.systemGrey,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(CupertinoIcons.info,
                        size: 20, color: CupertinoColors.white),
                  ),
                  title: const Text('WeatherApp'),
                  trailing: Icon(CupertinoIcons.right_chevron,
                      color: widget.getColor(widget.selectedColor)),
                  onTap: () => _showAboutDialog(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}