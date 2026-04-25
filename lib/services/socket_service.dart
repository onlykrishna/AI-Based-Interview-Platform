import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:get/get.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/material.dart';

class SocketService extends GetxService {
  late IO.Socket socket;
  final RxBool isConnected = false.obs;

  Future<SocketService> init() async {
    String baseUrl;
    try {
      baseUrl = dotenv.env['BACKEND_URL'] ?? 'http://192.168.1.10:3000';
    } catch (e) {
      print('SocketService: dotenv not initialized, using default URL. Error: $e');
      baseUrl = 'http://192.168.1.10:3000';
    }
    
    socket = IO.io(baseUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
    });

    socket.onConnect((_) {
      print('Socket connected to backend: ${socket.id}');
      isConnected.value = true;
      
      // Ping check
      print('📡 Sending ping...');
      socket.emit('ping');
    });

    socket.on('pong', (_) {
      print('🏓 Pong received from server!');
    });

    socket.onDisconnect((_) {
      print('Socket disconnected from backend');
      isConnected.value = false;
    });

    // Global error listener
    socket.on('interview_error', (data) {
      final message = data['message'] ?? 'Unknown error';
      print('❌ Interview Error: $message');
      Get.snackbar(
        'Interview Error', 
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
    });

    socket.on('joined', (data) {
      print('✅ Successfully joined interview room');
    });

    socket.connect();
    return this;
  }

  void joinInterview(String interviewId) {
    if (isConnected.value) {
      socket.emit('join_interview', {'interviewId': interviewId});
      print('Joined interview room: $interviewId');
    } else {
      print('Socket not connected. Queuing join for $interviewId');
      socket.connect();
      late Worker worker;
      worker = ever(isConnected, (connected) {
        if (connected) {
          socket.emit('join_interview', {'interviewId': interviewId});
          print('Joined interview room after reconnection: $interviewId');
          worker.dispose();
        }
      });
    }
  }

  void sendResponse(String interviewId, String responseText) {
    if (isConnected.value) {
      socket.emit('send_response', {
        'interviewId': interviewId,
        'responseText': responseText,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } else {
      print('Cannot send response: Socket disconnected');
    }
  }

  void onQuestionReceived(Function(dynamic) callback) {
    socket.on('receive_question', callback);
  }

  void onEvaluationReceived(Function(dynamic) callback) {
    socket.on('response_received', callback);
  }

  void sendResponseRaw(Map<String, dynamic> responseData) {
    if (isConnected.value) {
      socket.emit('send_response', responseData);
      print('✓ Response sent map: $responseData');
    }
  }

  void requestNextQuestion() {
    socket.emit('request_next_question');
    print('✓ Next question requested');
  }

  void emitAudioChunk(String interviewId, List<int> chunk) {
    if (isConnected.value) {
      socket.emit('audio_chunk', {
        'interviewId': interviewId,
        'data': chunk,
        'timestamp': DateTime.now().toIso8601String(),
      });
    }
  }

  @override
  void onClose() {
    socket.dispose();
    super.onClose();
  }
}
