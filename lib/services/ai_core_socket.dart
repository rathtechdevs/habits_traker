import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// Flutter-side WebSocket client that maintains a persistent connection
/// to the Python AI Core running on localhost:8765.
///
/// Emits typed events via streams so providers can react to state changes,
/// transcript updates, AI chunks, and commands in real-time.
class AICoreSocket {
  static final AICoreSocket _instance = AICoreSocket._internal();
  factory AICoreSocket() => _instance;
  AICoreSocket._internal();

  WebSocketChannel? _channel;
  bool _connected = false;
  Timer? _reconnectTimer;

  // ── Outbound event streams ────────────────────────────
  final _stateController     = StreamController<Map<String, dynamic>>.broadcast();
  final _transcriptController = StreamController<Map<String, dynamic>>.broadcast();
  final _aiChunkController   = StreamController<String>.broadcast();
  final _aiDoneController    = StreamController<String>.broadcast();
  final _commandController   = StreamController<Map<String, dynamic>>.broadcast();
  final _wakeController      = StreamController<Map<String, dynamic>>.broadcast();
  final _volumeController    = StreamController<double>.broadcast();

  Stream<Map<String, dynamic>> get onStateUpdate  => _stateController.stream;
  Stream<Map<String, dynamic>> get onTranscript   => _transcriptController.stream;
  Stream<String>               get onAIChunk      => _aiChunkController.stream;
  Stream<String>               get onAIDone       => _aiDoneController.stream;
  Stream<Map<String, dynamic>> get onCommand      => _commandController.stream;
  Stream<Map<String, dynamic>> get onWakeDetected => _wakeController.stream;
  Stream<double>               get onAudioVolume  => _volumeController.stream;

  bool get isConnected => _connected;

  // ── Connect ───────────────────────────────────────────
  void connect({String host = 'localhost', int port = 8765}) {
    if (_connected) return;

    try {
      final uri = Uri.parse('ws://$host:$port');
      _channel = WebSocketChannel.connect(uri);
      _connected = true;
      _reconnectTimer?.cancel();

      debugPrint('[AI-CORE] Connected to ws://$host:$port');

      _channel!.stream.listen(
        (data) => _onMessage(data),
        onError: (e) {
          debugPrint('[AI-CORE] Socket error: $e');
          _handleDisconnect();
        },
        onDone: () {
          debugPrint('[AI-CORE] Socket closed.');
          _handleDisconnect();
        },
      );
    } catch (e) {
      debugPrint('[AI-CORE] Connection failed: $e');
      _handleDisconnect();
    }
  }

  void _handleDisconnect() {
    _connected = false;
    _channel = null;
    // Auto-reconnect every 3 seconds
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      debugPrint('[AI-CORE] Attempting reconnect…');
      connect();
      if (_connected) _reconnectTimer?.cancel();
    });
  }

  // ── Message router ────────────────────────────────────
  void _onMessage(dynamic raw) {
    try {
      final msg = jsonDecode(raw as String) as Map<String, dynamic>;
      final type = msg['type'] as String? ?? '';

      switch (type) {
        case 'state_update':
          _stateController.add(msg);
          break;
        case 'transcript':
          _transcriptController.add(msg);
          break;
        case 'ai_chunk':
          _aiChunkController.add(msg['text'] as String? ?? '');
          break;
        case 'ai_done':
          _aiDoneController.add(msg['text'] as String? ?? '');
          break;
        case 'command':
          _commandController.add(msg);
          break;
        case 'wake_detected':
          _wakeController.add(msg);
          break;
        case 'model_switch':
          _stateController.add(msg);
          break;
        case 'audio_volume':
          final val = (msg['level'] as num?)?.toDouble() ?? 0.0;
          _volumeController.add(val);
          break;
        default:
          debugPrint('[AI-CORE] Unknown event: $type');
      }
    } catch (e) {
      debugPrint('[AI-CORE] Parse error: $e');
    }
  }

  // ── Send events to Python ─────────────────────────────
  void send(Map<String, dynamic> payload) {
    if (_connected && _channel != null) {
      _channel!.sink.add(jsonEncode(payload));
    }
  }

  void sendText(String text) {
    send({'type': 'send_text', 'text': text});
  }

  void switchModel(String modelKey) {
    send({'type': 'switch_model', 'value': modelKey});
  }

  void setPersonality(String personality) {
    send({'type': 'set_personality', 'value': personality});
  }

  void setLanguage(String language) {
    send({'type': 'set_language', 'value': language});
  }

  void pushContext(Map<String, dynamic> context) {
    send({'type': 'user_context', 'data': context});
  }

  void stopListening() {
    send({'type': 'stop_listening'});
  }

  void manualWake() {
    send({'type': 'manual_wake'});
  }

  // ── Cleanup ───────────────────────────────────────────
  void disconnect() {
    _reconnectTimer?.cancel();
    _channel?.sink.close();
    _connected = false;
  }

  void dispose() {
    disconnect();
    _stateController.close();
    _transcriptController.close();
    _aiChunkController.close();
    _aiDoneController.close();
    _commandController.close();
    _wakeController.close();
    _volumeController.close();
  }
}
