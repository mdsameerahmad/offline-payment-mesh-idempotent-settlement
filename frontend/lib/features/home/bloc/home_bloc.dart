import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' as foundation;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/account_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/upi_repository.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

class LoadAccounts extends HomeEvent {}

class LoadTransactions extends HomeEvent {}

class RefreshHome extends HomeEvent {}

class BalanceUpdated extends HomeEvent {
  const BalanceUpdated(this.account);
  final AccountModel account;

  @override
  List<Object?> get props => [account];
}

class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.initial,
    this.accounts = const [],
    this.transactions = const [],
    this.error = '',
  });

  final HomeStatus status;
  final List<AccountModel> accounts;
  final List<TransactionModel> transactions;
  final String error;

  HomeState copyWith({
    HomeStatus? status,
    List<AccountModel>? accounts,
    List<TransactionModel>? transactions,
    String? error,
  }) {
    return HomeState(
      status: status ?? this.status,
      accounts: accounts ?? this.accounts,
      transactions: transactions ?? this.transactions,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [status, accounts, transactions, error];
}

enum HomeStatus { initial, loading, success, error, pending }

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc({required UpiRepository repository})
      : _repository = repository,
        super(const HomeState()) {
    on<LoadAccounts>(_onLoadAccounts);
    on<LoadTransactions>(_onLoadTransactions);
    on<RefreshHome>(_onRefreshHome);
    on<BalanceUpdated>(_onBalanceUpdated);

    _repository.connectWebSocket();
    _balanceSubscription = _repository.balanceStream('user1@upimesh').listen(
      (account) {
        add(BalanceUpdated(account));
      },
      onError: (error) {
        // Handle WebSocket errors
        foundation.debugPrint('WebSocket balance stream error: $error');
      },
    );
  }

  final UpiRepository _repository;
  late final StreamSubscription _balanceSubscription;

  @override
  Future<void> close() {
    _balanceSubscription.cancel();
    _repository.disconnectWebSocket();
    return super.close();
  }

  Future<void> _onLoadAccounts(LoadAccounts event, Emitter<HomeState> emit) async {
    emit(state.copyWith(status: HomeStatus.loading));
    try {
      final accounts = await _repository.loadAccounts();
      emit(state.copyWith(status: HomeStatus.success, accounts: accounts, error: ''));
    } catch (e) {
      emit(state.copyWith(status: HomeStatus.error, error: e.toString()));
    }
  }

  Future<void> _onLoadTransactions(
    LoadTransactions event,
    Emitter<HomeState> emit,
  ) async {
    emit(state.copyWith(status: HomeStatus.pending));
    try {
      final transactions = await _repository.loadTransactions();
      emit(
        state.copyWith(
          status: HomeStatus.success,
          transactions: transactions,
          error: '',
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: HomeStatus.error, error: e.toString()));
    }
  }

  Future<void> _onRefreshHome(RefreshHome event, Emitter<HomeState> emit) async {
    emit(state.copyWith(status: HomeStatus.loading));
    try {
      final accounts = await _repository.loadAccounts();
      final transactions = await _repository.loadTransactions();
      emit(
        state.copyWith(
          status: HomeStatus.success,
          accounts: accounts,
          transactions: transactions,
          error: '',
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: HomeStatus.error, error: e.toString()));
    }
  }

  void _onBalanceUpdated(BalanceUpdated event, Emitter<HomeState> emit) {
    final updatedAccounts = state.accounts.map((account) {
      return account.vpa == event.account.vpa ? event.account : account;
    }).toList();
    emit(state.copyWith(accounts: updatedAccounts));
  }
}
