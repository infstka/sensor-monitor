import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'api_service.dart';

class WebSocketService {
  final Function(TemperatureData) onMessage;
  late WebSocketChannel _channel;

  WebSocketService(this.onMessage) {
    _channel = WebSocketChannel.connect(
      Uri.parse(''),
    );

    _channel.stream.listen((message) {
      final data = jsonDecode(message);
      final temp = TemperatureData(
          value: (data['value'] as num).toDouble(),
          timestamp: DateTime.parse(data['timestamp']),
      );
      onMessage(temp);
    });
  }
  void dispose() {
    _channel.sink.close();
  }
}