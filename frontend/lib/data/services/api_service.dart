import 'package:dio/dio.dart';

import '../../core/constants/api_config.dart';
import '../models/account_model.dart';
import '../models/mesh_models.dart';
import '../models/transaction_model.dart';

class ApiService {
  ApiService._internal()
      : _dio = Dio(
          BaseOptions(
            baseUrl: ApiConfig.baseUrl,
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 20),
            headers: {'Content-Type': 'application/json'},
          ),
        );

  static final ApiService instance = ApiService._internal();

  final Dio _dio;

  Future<List<AccountModel>> getAccounts() async {
    final response = await _dio.get<List<dynamic>>('/api/accounts');
    final List<dynamic> rows = response.data ?? <dynamic>[];
    return rows
        .whereType<Map<String, dynamic>>()
        .map(AccountModel.fromJson)
        .toList();
  }

  Future<List<TransactionModel>> getTransactions() async {
    final response = await _dio.get<List<dynamic>>('/api/transactions');
    final List<dynamic> rows = response.data ?? <dynamic>[];
    return rows
        .whereType<Map<String, dynamic>>()
        .map(TransactionModel.fromJson)
        .toList();
  }

  Future<MeshStateModel> getMeshState() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/mesh/state');
    return MeshStateModel.fromJson(response.data ?? <String, dynamic>{});
  }

  Future<Map<String, dynamic>> demoSend(DemoSendRequestModel request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/demo/send',
      data: request.toJson(),
    );
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> gossip() async {
    final response =
        await _dio.post<Map<String, dynamic>>('/api/mesh/gossip', data: {});
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> flush() async {
    final response =
        await _dio.post<Map<String, dynamic>>('/api/mesh/flush', data: {});
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> reset() async {
    final response =
        await _dio.post<Map<String, dynamic>>('/api/mesh/reset', data: {});
    return response.data ?? <String, dynamic>{};
  }
}
