import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:get/get.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class SocketService extends GetxService {
  late IO.Socket socket;
  final RxBool isConnected = false.obs;

  Future<SocketService> init() async {
    // Determine backend URL. Assuming local server on Android uses 10.0.2.2 usually,
    // but actual device needs local LAN IP (e.g. 192.168.x.x) or production URL
    String baseUrl = dotenv.env['BACKEND_URL'] ?? 'http://192.168.1.10:3000'; 

    socket = IO.io(baseUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
    });

    socket.onConnect((_) {
      print('Socket connected to backend');
      isConnected.value = true;
    });

    socket.onDisconnect((_) {
      print('Socket disconnected from backend');
      isConnected.value = false;
    });

    socket.connect();
    return this;
  }

  void joinInterview(String interviewId) {
    if (isConnected.value) {
      socket.emit('join_interview', {'interviewId': interviewId});
      print('Joined interview room: $interviewId');
    } else {
      print('Socket is not connected. Attempting to reconnect...');
      socket.connect();
    }
  }

  void sendResponse(String interviewId, String responseText) {
    if (isConnected.value) {
      socket.emit('send_response', {
        'interviewId': interviewId,
        'responseText': responseText,
        'timestamp': DateTime.now().toIso8601String(),
      });
    }
  }

  void onQuestionReceived(Function(dynamic) callback) {
    socket.on('receive_question', callback);
  }

  void onEvaluationReceived(Function(dynamic) callback) {
    // Some backend patterns emit feedback instead of response_received, so listen to both if necessary
    socket.on('response_received', callback);
    socket.on('analysis_complete', callback); // Support Phase 3F format
  }

  /// Used by Phase 3 interview controller to send raw MAP data instead of positional args
  void sendResponseRaw(Map<String, dynamic> responseData) {
    if (isConnected.value) {
      socket.emit('send_response', responseData);
      print('✓ Response sent map: $responseData');
    }
  }

  /// Request next question
  void requestNextQuestion() {
    socket.emit('request_next_question');
    print('✓ Next question requested');
  }

  /// End interview
  void endInterview() {
    socket.emit('end_interview');
    print('✓ Interview ended');
  }

  @override
  void onClose() {
    socket.dispose();
    super.onClose();
  }
}
