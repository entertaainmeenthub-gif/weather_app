import 'package:flutter/material.dart';

import 'gemini_service.dart';
import 'weather_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController cityController = TextEditingController();

  String? cityName;
  double? temperature;
  String? condition;
  String? humidity;
  String? windSpeed;
  String advice = '';

  bool isLoading = false;
  bool isAdviceLoading = false;

  @override
  void dispose() {
    cityController.dispose();
    super.dispose();
  }

  Future<void> fetchWeather() async {
    final query = cityController.text.trim();
    if (query.isEmpty) {
      _showMessage('Enter a city name first.');
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      isLoading = true;
      isAdviceLoading = false;
      advice = '';
    });

    try {
      final data = await WeatherService.getWeather(query);
      final current = data['current'] as Map<String, dynamic>;
      final location = data['location'] as Map<String, dynamic>;
      final city = location['name'] as String? ?? query;
      final temp = (current['temp_c'] as num?)?.toDouble() ?? 0;
      final weatherCondition =
          (current['condition'] as Map<String, dynamic>)['text'] as String? ??
              'Unknown';
      final hum = current['humidity'].toString();
      final wind = current['wind_kph'].toString();

      if (!mounted) {
        return;
      }

      setState(() {
        cityName = city;
        temperature = temp;
        condition = weatherCondition;
        humidity = '$hum %';
        windSpeed = '$wind kph';
        isLoading = false;
        isAdviceLoading = true;
      });

      final aiAdvice = await GeminiService.getWeatherAdvice(
        weatherCondition,
        temp,
        city,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        advice = aiAdvice;
        isAdviceLoading = false;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        isLoading = false;
        isAdviceLoading = false;
      });

      _showMessage(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  IconData _resolveWeatherIcon(String? text) {
    final value = (text ?? '').toLowerCase();
    if (value.contains('sun') || value.contains('clear')) {
      return Icons.wb_sunny_rounded;
    }
    if (value.contains('rain') || value.contains('drizzle')) {
      return Icons.grain_rounded;
    }
    if (value.contains('storm') || value.contains('thunder')) {
      return Icons.thunderstorm_rounded;
    }
    if (value.contains('snow') || value.contains('ice')) {
      return Icons.ac_unit_rounded;
    }
    return Icons.cloud_queue_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasWeather = cityName != null && condition != null && temperature != null;

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFFFE2C9),
              Color(0xFFFFF7F0),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Sunset Weather',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF5F2417),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'A warmer editorial take on the same live weather and AI advice flow.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: const Color(0xFF8B4C35),
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(32),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFFC8E55),
                      Color(0xFFEF6C45),
                      Color(0xFFD85F4D),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33D86643),
                      blurRadius: 28,
                      offset: Offset(0, 18),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Find a city',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: cityController,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => fetchWeather(),
                      decoration: InputDecoration(
                        hintText: 'Search the forecast mood',
                        prefixIcon: const Icon(Icons.location_pin),
                        filled: true,
                        fillColor: const Color(0xFFFDF0E8),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: isLoading ? null : fetchWeather,
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: const Color(0xFF4F1F18),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        icon: const Icon(Icons.travel_explore_rounded),
                        label: const Text('Explore conditions'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              if (isLoading)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEFE3),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LinearProgressIndicator(
                        minHeight: 8,
                        borderRadius: BorderRadius.all(Radius.circular(999)),
                      ),
                      SizedBox(height: 14),
                      Text('Collecting a fresh weather snapshot...'),
                    ],
                  ),
                ),
              if (!isLoading && !hasWeather)
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1E6),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: const Color(0xFFFFD4BA)),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Design notes',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF6B2E1A),
                        ),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'This version leans into bold type, warm gradients, and magazine-like spacing instead of glass effects.',
                        style: TextStyle(
                          color: Color(0xFF8C4A31),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              if (hasWeather) ...[
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4F1F18),
                    borderRadius: BorderRadius.circular(34),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Current scene',
                                  style: TextStyle(
                                    color: Color(0xFFFFC9B3),
                                    letterSpacing: 1.2,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  cityName!,
                                  style: const TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0x26FFFFFF),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    condition!,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            _resolveWeatherIcon(condition),
                            size: 46,
                            color: const Color(0xFFFFC46D),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text(
                        '${temperature!.round()}°C',
                        style: const TextStyle(
                          fontSize: 66,
                          height: 1,
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _StatBlock(
                        label: 'Humidity',
                        value: humidity!,
                        icon: Icons.water_drop_rounded,
                        color: const Color(0xFFFFE0CC),
                        iconColor: const Color(0xFFE26E3C),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _StatBlock(
                        label: 'Wind',
                        value: windSpeed!,
                        icon: Icons.air_rounded,
                        color: const Color(0xFFFFEFE3),
                        iconColor: const Color(0xFF8A3E28),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4EA),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: const Color(0xFFFFDABF)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFFEF6C45),
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            'Sunset AI advice',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF612919),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      if (isAdviceLoading)
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            LinearProgressIndicator(
                              minHeight: 8,
                              borderRadius: BorderRadius.all(Radius.circular(999)),
                            ),
                            SizedBox(height: 12),
                            Text('Gemini is writing a short warm-weather note...'),
                          ],
                        )
                      else
                        Text(
                          advice,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: const Color(0xFF80442F),
                            height: 1.5,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatBlock extends StatelessWidget {
  const _StatBlock({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.iconColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor),
          const SizedBox(height: 14),
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              color: Color(0xFF8C4A31),
              letterSpacing: 1,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF582515),
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}
