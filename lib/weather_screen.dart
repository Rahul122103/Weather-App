import 'dart:convert';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:weather_app/additional_info_items.dart';
import 'package:weather_app/hourly_forcast_items.dart';
import 'package:http/http.dart' as http;
import 'package:weather_app/secret_file.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  Future<Map<String, dynamic>> getCurrentWeather() async {
    try {
      String cityname = "London";
      final result = await http.get(
        Uri.parse(
          'https://api.openweathermap.org/data/2.5/forecast?q=$cityname&APPID=$openweatherAPI',
        ),
      );
      // Decode
      final data = jsonDecode(result.body);
      if (data["cod"] != "200") {
        throw "Unexpected error";
      }
      return data;
    } catch (e) {
      throw e.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Weather App",

          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,

        actions: [
          IconButton(
            onPressed: () {
              setState(() {});
            },

            icon: Icon(Icons.refresh),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: FutureBuilder<Map<String, dynamic>>(
          future: getCurrentWeather(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Text("${snapshot.error}");
            }
            final data = snapshot.data!;
            final currentweatherdata = data["list"][0];
            final currentemp = currentweatherdata["main"]["temp"];
            final currentsky = currentweatherdata["weather"][0]["main"];
            final currentPressure = currentweatherdata["main"]["pressure"];
            final currentWindSpeed = currentweatherdata["wind"]["speed"];
            final currenHumidity = currentweatherdata["main"]["humidity"];

            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // Main Card
                  // Placeholder(fallbackHeight: 250),
                  SizedBox(
                    width: double.infinity,
                    child: Card(
                      elevation: 20,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),

                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              children: [
                                Text(
                                  "$currentemp K",

                                  style: TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                SizedBox(height: 16),

                                Icon(
                                  currentsky == "Clouds" || currentsky == "Rain"
                                      ? Icons.cloud
                                      : Icons.sunny,
                                  size: 64,
                                ),

                                SizedBox(height: 16),

                                Text(
                                  currentsky,
                                  style: TextStyle(fontSize: 20),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // weatherforcast card
                  SizedBox(height: 20),

                  Text(
                    " Hourly Forecast",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  // SizedBox(height: 16),
                  // SingleChildScrollView(
                  //   scrollDirection: Axis.horizontal,
                  //   child: Row(
                  //     children: [
                  //       for (int i = 0; i < 39; i++)
                  //         HourlyForecastItem(
                  //           time: data["list"][i + 1]["dt"].toString(),
                  //           icon:
                  //               data["list"][i + 1]["weather"][0]["main"] ==
                  //                       "Clouds" ||
                  //                   data["list"][i + 1]["weather"][0]["main"] ==
                  //                       "Rain"
                  //               ? Icons.cloud
                  //               : Icons.sunny,
                  //           temperature: data["list"][i + 1]["main"]["temp"]
                  //               .toString(),
                  //         ),
                  //     ],
                  //   ),
                  // ),
                  SizedBox(
                    height: 120,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: 5,
                      itemBuilder: (context, index) {
                        final dateAndTime = DateTime.parse(
                          data["list"][index + 1]["dt_txt"],
                        );
                        return HourlyForecastItem(
                          time: DateFormat.jm().format(dateAndTime),
                          temperature: data["list"][index + 1]["main"]["temp"]
                              .toString(),
                          icon:
                              data["list"][index + 1]["weather"][0]["main"] ==
                                      "Clouds" ||
                                  data["list"][index +
                                          1]["weather"][0]["main"] ==
                                      "Rain"
                              ? Icons.cloud
                              : Icons.sunny,
                        );
                      },
                    ),
                  ),

                  // Additional information
                  SizedBox(height: 20),
                  Text(
                    "Additional Information",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      AdditionalInfoItems(
                        icon: Icons.water_drop,
                        lable: "Humidity",
                        value: currenHumidity.toString(),
                      ),
                      AdditionalInfoItems(
                        icon: Icons.air,
                        lable: "Wind Speed",
                        value: currentWindSpeed.toString(),
                      ),
                      AdditionalInfoItems(
                        icon: Icons.beach_access,
                        lable: "Pressure",
                        value: currentPressure.toString(),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
