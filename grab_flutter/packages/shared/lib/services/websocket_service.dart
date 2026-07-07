import 'dart:async';
import 'package:socket_io_client/socket_io_client.dart' as io;

/// Socket.IO WebSocket service for real-time communication
class WebSocketService {
  WebSocketService({required this.serverUrl});

  final String serverUrl;
  io.Socket? _socket;
  final _eventControllers = <String, StreamController<dynamic>>{};

  bool get isConnected => _socket?.connected ?? false;

  /// Connect to the WebSocket server
  void connect({String? authToken}) {
    if (_socket != null && _socket!.connected) return;

    _socket = io.io(
      serverUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .enableAutoConnect()
          .enableReconnection()
          .setReconnectionAttempts(10)
          .setReconnectionDelay(1000)
          .setAuth({'token': authToken})
          .build(),
    );

    _socket!.onConnect((_) {
      print('[WS] Connected to $serverUrl');
    });

    _socket!.onDisconnect((_) {
      print('[WS] Disconnected');
    });

    _socket!.onConnectError((data) {
      print('[WS] Connection error: $data');
    });

    _socket!.onReconnect((_) {
      print('[WS] Reconnected');
    });
  }

  /// Disconnect from the WebSocket server
  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    _eventControllers.values.forEach((c) => c.close());
    _eventControllers.clear();
  }

  /// Listen to a specific event
  Stream<T> on<T>(String event) {
    if (!_eventControllers.containsKey(event)) {
      final controller = StreamController<T>.broadcast();
      _eventControllers[event] = controller;
      _socket?.on(event, (data) {
        if (!controller.isClosed) {
          controller.add(data as T);
        }
      });
    }
    return _eventControllers[event]!.stream.cast<T>();
  }

  /// Emit an event with data
  void emit(String event, [dynamic data]) {
    if (_socket?.connected ?? false) {
      _socket!.emit(event, data);
    } else {
      print('[WS] Cannot emit: not connected');
    }
  }

  /// Emit an event and wait for acknowledgement
  void emitWithAck(String event, dynamic data, Function ack) {
    if (_socket?.connected ?? false) {
      _socket!.emitWithAck(event, data, ack: ack);
    }
  }

  /// Remove listener for a specific event
  void off(String event) {
    _socket?.off(event);
    _eventControllers[event]?.close();
    _eventControllers.remove(event);
  }
}
