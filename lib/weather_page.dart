import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:weather_app_api/repo.dart';
import 'package:weather_app_api/weather_model.dart';
import 'package:weather_app_api/repo_forecast.dart';

class WeatherHomePage extends StatefulWidget {
  const WeatherHomePage({super.key});

  @override
  State<WeatherHomePage> createState() => _WeatherHomePageState();
}

class _WeatherHomePageState extends State<WeatherHomePage> {
  TextEditingController controller = TextEditingController();
  WeatherModel? weatherModel;
  List? forecastData;

  String formatTime(int? timestamp) {
    if (timestamp == null) return "--";
    DateTime date = DateTime.fromMillisecondsSinceEpoch(
      timestamp * 1000,
      isUtc: true,
    ).toLocal();
    return "${date.hour}:${date.minute.toString().padLeft(2, '0')} ${date.day}-${date.month}-${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Weather App',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 28.sp,
          ),
        ),
        backgroundColor: const Color(0xFF2196F3),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF2196F3), Color(0xFF0D4889)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      decoration: InputDecoration(
                        hintText: 'Enter city name (e.g. Mumbai)',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  ElevatedButton(
                    onPressed: () async {
                      weatherModel = await Repo().getWeather(controller.text);

                      forecastData = await RepoForecast().getForecast(
                        controller.text,
                      );

                      DateTime now = DateTime.now();
                      forecastData = forecastData!.where((f) {
                        DateTime dt = DateTime.parse(f['dt_txt']);
                        return dt.isAfter(now);
                      }).toList();

                      setState(() {});
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.blue[800],
                    ),
                    child: const Text('Search'),
                  ),
                ],
              ),
              SizedBox(height: 20.h),
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
                color: Colors.white.withOpacity(0.6),
                child: Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${weatherModel?.name ?? "--"}',
                                style: TextStyle(
                                  fontSize: 25.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                '${weatherModel?.weather?[0].main ?? "--"}',
                                style: TextStyle(fontSize: 20.sp),
                              ),
                            ],
                          ),
                          Column(
                            children: [
                              Text(
                                '${weatherModel?.main?.temp ?? "--"}°',
                                style: TextStyle(
                                  fontSize: 36.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Image.network(
                                'https://openweathermap.org/img/wn/${weatherModel?.weather?.isNotEmpty == true ? weatherModel!.weather!.first.icon : "01d"}@2x.png',
                                width: 64.w,
                                height: 64.h,
                              ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.opacity,
                                color: Colors.blue,
                                size: 20.sp,
                              ),
                              SizedBox(width: 6.w),
                              Text(
                                'Humidity: ${weatherModel?.main?.humidity ?? "--"}',
                                style: TextStyle(fontSize: 12.sp),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Icon(Icons.air, color: Colors.blue, size: 20.sp),
                              SizedBox(width: 6.w),
                              Text(
                                'Wind: ${weatherModel?.wind?.speed ?? "--"} m/s',
                                style: TextStyle(fontSize: 12.sp),
                              ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        'Last updated: ${formatTime(weatherModel?.dt)}',
                        style: TextStyle(fontSize: 12.sp),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20.h),
              Text(
                'Weather Forecast',
                style: TextStyle(
                  fontSize: 25.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 12.h),
              SizedBox(
                height: 145.h,
                child: forecastData == null || forecastData!.isEmpty
                    ? Center(
                        child: Text(
                          "--",
                          style: TextStyle(color: Colors.white),
                        ),
                      )
                    : ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: forecastData!.length >= 5
                            ? 5
                            : forecastData!.length,
                        separatorBuilder: (_, __) => SizedBox(width: 12.w),
                        itemBuilder: (context, index) {
                          final f = forecastData![index];
                          final dt = DateTime.parse(f['dt_txt']);

                          final temp = f['main'] != null
                              ? f['main']['temp']
                              : "--";
                          final weatherMain =
                              (f['weather'] != null && f['weather'].isNotEmpty)
                              ? f['weather'][0]['main']
                              : "--";
                          final icon =
                              (f['weather'] != null && f['weather'].isNotEmpty)
                              ? f['weather'][0]['icon']
                              : "01d";

                          return Container(
                            width: 120.w,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.6),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            padding: EdgeInsets.all(10.w),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "${dt.hour}:${dt.minute.toString().padLeft(2, '0')}",
                                  style: TextStyle(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 2.h),
                                Image.network(
                                  'https://openweathermap.org/img/wn/$icon@2x.png',
                                  width: 48.w,
                                  height: 48.h,
                                ),
                                SizedBox(height: 2.h),
                                Text(
                                  "$temp°C",
                                  style: TextStyle(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 2.h),
                                Text(
                                  "$weatherMain",
                                  style: TextStyle(fontSize: 13.sp),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
