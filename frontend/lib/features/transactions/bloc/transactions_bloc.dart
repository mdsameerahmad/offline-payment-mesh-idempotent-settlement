import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' as foundation;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/upi_repository.dart';

sealed class TransactionsEvent extends Equatable {
  const TransactionsEvent();

  @override
  List<Object?> get props => [];
}

class TransactionsLoad extends TransactionsEvent {}

class TransactionReceived extends TransactionsEvent {
  const TransactionReceived(this.transaction);
  final TransactionModel transaction;

  @override
  List<Object?> get props => [transaction];
}

class TransactionsState extends Equatable {
  const TransactionsState({
    this.status = TransactionsStatus.initial,
    this.transactions = const [],
    this.error = '',
  });

  final TransactionsStatus status;
  final List<TransactionModel> transactions;
  final String error;

  TransactionsState copyWith({
    TransactionsStatus? status,
    List<TransactionModel>? transactions,
    String? error,
  }) {
    return TransactionsState(
      status: status ?? this.status,
      transactions: transactions ?? this.transactions,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [status, transactions, error];
}

enum TransactionsStatus { initial, loading, success, error, pending }

class TransactionsBloc extends Bloc<TransactionsEvent, TransactionsState> {
  TransactionsBloc({required UpiRepository repository})
      : _repository = repository,
        super(const TransactionsState()) {
    on<TransactionsLoad>(_onLoad);
    on<TransactionReceived>(_onTransactionReceived);

    _repository.connectWebSocket();
    _transactionSubscription = _repository.transactionStream.listen(
      (transaction) {
        add(TransactionReceived(transaction));
      },
      onError: (error) {
        // Handle WebSocket errors
        foundation.debugPrint('WebSocket transaction stream error: $error');
      },
    );
  }

  final UpiRepository _repository;
  late final StreamSubscription _transactionSubscription;

  @override
  Future<void> close() {
    _transactionSubscription.cancel();
    _repository.disconnectWebSocket();
    return super.close();
  }

  Future<void> _onLoad(
    TransactionsLoad event,
    Emitter<TransactionsState> emit,
  ) async {
    emit(state.copyWith(status: TransactionsStatus.loading));
    try {
      final rows = await _repository.loadTransactions();
      emit(
        state.copyWith(
          status: TransactionsStatus.success,
          transactions: rows,
          error: '',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: TransactionsStatus.error,
          error: e.toString(),
        ),
      );
    }
  }

  void _onTransactionReceived(
      TransactionReceived event, Emitter<TransactionsState> emit) {
    final updatedTransactions = List<TransactionModel>.from(state.transactions);
    updatedTransactions.insert(0, event.transaction); // Add new transaction to the top
    emit(state.copyWith(transactions: updatedTransactions));
  }
}
