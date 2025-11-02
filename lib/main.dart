import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_weather_app/models/weather_model.dart';

void main() {
  runApp(WeatherApp());
}

class WeatherApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Material App',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),

      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<String> sehirler = [
    "Ankara",
    "Mersin",
    "Bursa",
    "Isparta",
    "Antalya",
    "Ağrı",
    "İzmir",
    "Hatay",
    "Kayseri",
  ];

  String? secilenSehir;
  Future<Weather>? weatherFuture;

  void selectedCity(String sehir) {
    setState(() {
      secilenSehir = sehir;
      weatherFuture = getWeather(sehir);
    });
  }

  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.openweathermap.org/data/2.5',
      queryParameters: {
        "appid": 'fc5e3d6e5c4e5f8b368bbe3c4552b748',
        "lang": 'tr',
        "units": 'metric',
      },
    ),
  );

  Future<Weather> getWeather(String secilenSehir) async {
    final response = await dio.get(
      '/weather',
      queryParameters: {"q": secilenSehir},
    );
    var model = Weather.fromJson(response.data);
    debugPrint(model.main?.temp.toString());
    return model;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue.shade50,
        centerTitle: true,
        title: Text("Weather App"),
      ),

      body: Column(
        children: [
          if (weatherFuture != null)
            FutureBuilder(
              future: weatherFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text(snapshot.error.toString()));
                }
                if (snapshot.hasData) {
                  return _buildWeatherCard(snapshot.data!);
                }
                return Container();
              },
            ),
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.all(16),

              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemBuilder: (context, index) {
                final isSelected = secilenSehir == sehirler[index];
                return GestureDetector(
                  onTap: () => selectedCity(sehirler[index]),
                  child: Card(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primaryContainer
                        : null,
                    child: Center(
                      child: Text(
                        sehirler[index],
                        style: TextStyle(color: Colors.blue.shade500),
                      ),
                    ),
                  ),
                );
              },
              itemCount: sehirler.length,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherCard(Weather weather) {
    return Card(
      margin: EdgeInsets.all(16),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              weather.name!,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            SizedBox(height: 16),
            Text(
              weather.main!.temp!.round().toString() + "°",
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            SizedBox(height: 8),
            Text(weather.weather![0].description ?? 'Değer Bulunamadı!'),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Icon(Icons.water_drop),
                    SizedBox(height: 8),
                    Text(weather.main!.humidity!.toString()),
                  ],
                ),
                SizedBox(width: 32),
                Column(
                  children: [
                    Icon(Icons.wind_power),
                    Text(weather.wind!.speed!.toString()),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
