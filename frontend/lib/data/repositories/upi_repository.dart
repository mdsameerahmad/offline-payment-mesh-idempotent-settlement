import 'dart:convert';

import '../../core/constants/api_config.dart';
import '../models/account_model.dart';
import '../models/mesh_models.dart';
import '../models/transaction_model.dart';
import '../services/api_service.dart';
import '../services/websocket_service.dart';

class UpiRepository {
  UpiRepository({ApiService? apiService})
      : _apiService = apiService ?? ApiService.instance,
        _webSocketService = WebSocketService(ApiConfig.webSocketUrl);

  final ApiService _apiService;
  final WebSocketService _webSocketService;

  void connectWebSocket() {
    _webSocketService.connect();
  }

  void disconnectWebSocket() {
    _webSocketService.disconnect();
  }

  Stream<TransactionModel> get transactionStream {
    final stream = _webSocketService.stream;
    if (stream == null) {
      return const Stream.empty();
    }
    return stream
        .map((message) {
          try {
            final Map<String, dynamic> json = jsonDecode(message as String);
            return TransactionModel.fromJson(json);
          } catch (e) {
            return null;
          }
        })
        .where((tx) => tx != null)
        .cast<TransactionModel>();
  }

  Stream<AccountModel> balanceStream(String vpa) {
    final stream = _webSocketService.stream;
    if (stream == null) {
      return const Stream.empty();
    }
    return stream
        .map((message) {
          try {
            final Map<String, dynamic> json = jsonDecode(message as String);
            return AccountModel.fromJson(json);
          } catch (e) {
            return null;
          }
        })
        .where((account) => account != null && account.vpa == vpa)
        .cast<AccountModel>();
  }

  Future<List<AccountModel>> loadAccounts() => _apiService.getAccounts();

  Future<List<TransactionModel>> loadTransactions() => _apiService.getTransactions();

  Future<MeshStateModel> loadMeshState() => _apiService.getMeshState();

  Future<Map<String, dynamic>> injectPayment({
    required String senderVpa,
    required String receiverVpa,
    required double amount,
    required String pin,
  }) {
    return _apiService.demoSend(
      DemoSendRequestModel(
        senderVpa: senderVpa,
        receiverVpa: receiverVpa,
        amount: amount,
        pin: pin,
      ),
    );
  }

  Future<Map<String, dynamic>> runGossip() => _apiService.gossip();

  Future<Map<String, dynamic>> flushBridge() => _apiService.flush();
}
