import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class WebSocketService {
  WebSocketChannel? _channel;
  final String _url;
  Stream<dynamic>? _stream;

  WebSocketService(this._url);

  Stream<dynamic> connect() {
    if (_channel != null) {
      return _stream!;
    }
    try {
      _channel = WebSocketChannel.connect(Uri.parse(_url));
      _stream = _channel!.stream.asBroadcastStream();
      debugPrint('WebSocket connected to: $_url');
    } catch (e) {
      debugPrint('WebSocket connection failed: $e');
      _stream = const Stream.empty().asBroadcastStream();
    }
    return _stream!;
  }

  void sendMessage(String message) {
    if (_channel != null) {
      _channel!.sink.add(message);
    } else {
      debugPrint('WebSocket not connected, cannot send message.');
    }
  }

  void disconnect() {
    if (_channel != null) {
      _channel!.sink.close();
      _channel = null;
      _stream = null;
      debugPrint('WebSocket disconnected.');
    }
  }

  Stream<dynamic>? get stream => _stream;
}