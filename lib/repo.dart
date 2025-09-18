import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:weather_app_api/weather_model.dart';

class Repo {
  getWeather(String? city) async {
    var url =
        "https://api.openweathermap.org/data/2.5/weather?q=$city&appid=c1a7b17fe83449399915535eeeab5370";

    final res = await http.get(Uri.parse(url));

    var resBody = res.body;

    if (res.statusCode == 200) {
      return WeatherModel.fromJson(json.decode(resBody));
    } else {
      throw Exception("Failed to load weather");
    }
  }
}
