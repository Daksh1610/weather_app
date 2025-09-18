import 'dart:convert';
import 'package:http/http.dart' as http;

class RepoForecast {
  getForecast(String? city) async {
    var url =
        "https://api.openweathermap.org/data/2.5/forecast?q=$city&units=metric&appid=c1a7b17fe83449399915535eeeab5370";

    final res = await http.get(Uri.parse(url));

    if (res.statusCode == 200) {
      var data = json.decode(res.body);

      return data['list'] as List;
    } else {
      throw Exception("Failed to load forecast");
    }
  }
}
