import 'dart:convert';
import 'package:http/http.dart' as http;

class TemperatureData {
  final double value;
  final DateTime timestamp;

  TemperatureData({required this.value, required this.timestamp});
}

class ApiService {
  static const String baseUrl = 'http://localhost:3000';

  static Future<List<TemperatureData>> getTemperatureHistory() async {
    final response = await http.get(Uri.parse('$baseUrl/data'));

    if (response.statusCode == 200) {
      final List<dynamic> jsonData = jsonDecode(response.body);
      return jsonData.map((item) {
        return TemperatureData(
            value: (item['value'] as num).toDouble(),
            timestamp: DateTime.parse(item['timestamp']),
        );
      }).toList();
    } else {
      throw Exception('Ошибка при загрузке данных');
    }
  }
}