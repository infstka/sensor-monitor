import 'package:flutter/material.dart';
import 'api_service.dart';
import 'websocket_service.dart';
import 'chart_widget.dart';

void main() {
  runApp(const SensorApp());
}

class SensorApp extends StatefulWidget {
  const SensorApp({super.key});

  @override
  State<SensorApp> createState() => _SensorAppState();
}

class _SensorAppState extends State<SensorApp> {
  final List<TemperatureData> _data = [];
  late WebSocketService _ws;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    _initWebSocket();
  }

  Future<void> _loadInitialData() async {
    final history = await ApiService.getTemperatureHistory();
    setState(() {
      _data.addAll(history);
    });
  }

  void _initWebSocket() {
    _ws = WebSocketService((newData) {
      setState(() {
        _data.add(newData);
      });
    });
  }

  @override
  void dispose() {
    _ws.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sensor Monitor',
      theme: ThemeData.light(),
      home: Scaffold(
        appBar: AppBar(
            centerTitle: true,
            backgroundColor: Colors.orange,
            title: const Text('Температура в реальном времени')),
        body: Padding(
          padding: const EdgeInsets.all(12.0),
          child: TemperatureChart(data: _data),
        ),
      ),
    );
  }
}