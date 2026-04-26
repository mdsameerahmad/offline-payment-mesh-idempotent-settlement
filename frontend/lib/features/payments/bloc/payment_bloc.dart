import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/upi_repository.dart';
import '../../home/bloc/home_bloc.dart';
import '../../transactions/bloc/transactions_bloc.dart';

sealed class PaymentEvent extends Equatable {
  const PaymentEvent();

  @override
  List<Object?> get props => [];
}

class PaymentLoad extends PaymentEvent {}

class SendPayment extends PaymentEvent {
  const SendPayment({
    required this.sender,
    required this.recipient,
    required this.amount,
    required this.pin,
    this.note,
  });

  final String sender;
  final String recipient;
  final double amount;
  final String pin;
  final String? note;

  @override
  List<Object?> get props => [sender, recipient, amount, pin, note];
}

sealed class PaymentState extends Equatable {
  const PaymentState();

  @override
  List<Object?> get props => [];
}

class PaymentInitial extends PaymentState {}

class PaymentLoading extends PaymentState {}

class PaymentPending extends PaymentState {
  const PaymentPending({required this.packetId});

  final String packetId;

  @override
  List<Object?> get props => [packetId];
}

class PaymentSuccess extends PaymentState {
  const PaymentSuccess({
    required this.referenceId,
    required this.uploadsAttempted,
    required this.outcome,
  });

  final String referenceId;
  final int uploadsAttempted;
  final String outcome;

  @override
  List<Object?> get props => [referenceId, uploadsAttempted, outcome];
}

class PaymentError extends PaymentState {
  const PaymentError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  PaymentBloc({
    required UpiRepository repository,
    required HomeBloc homeBloc,
    required TransactionsBloc transactionsBloc,
  })  : _repository = repository,
        _homeBloc = homeBloc,
        _transactionsBloc = transactionsBloc,
        super(PaymentInitial()) {
    on<PaymentLoad>((event, emit) => emit(PaymentInitial()));
    on<SendPayment>((event, emit) async {
      emit(PaymentLoading());
      try {
        // Optimistic UI update
        final uuid = const Uuid();
        final optimisticTransaction = TransactionModel(
          id: uuid.v4(), // Temporary ID
          packetHash: uuid.v4(), // Temporary hash
          senderVpa: event.sender,
          receiverVpa: event.recipient,
          amount: event.amount,
          signedAt: DateTime.now(),
          settledAt: DateTime.now(),
          status: TransactionStatus.pending,
          bridgeNodeId: 'optimistic',
          hopCount: 0,
        );
        _transactionsBloc.add(TransactionReceived(optimisticTransaction));

        // Assuming current balance is available in HomeBloc state
        final currentSenderAccount = _homeBloc.state.accounts
            .firstWhere((account) => account.vpa == event.sender);
        final currentReceiverAccount = _homeBloc.state.accounts
            .firstWhere((account) => account.vpa == event.recipient);

        final optimisticSenderAccount = currentSenderAccount.copyWith(
          balance: currentSenderAccount.balance - event.amount,
        );
        final optimisticReceiverAccount = currentReceiverAccount.copyWith(
          balance: currentReceiverAccount.balance + event.amount,
        );

        _homeBloc.add(BalanceUpdated(optimisticSenderAccount));
        _homeBloc.add(BalanceUpdated(optimisticReceiverAccount));

        final sendResponse = await _repository.injectPayment(
          senderVpa: event.sender,
          receiverVpa: event.recipient,
          amount: event.amount,
          pin: event.pin,
        );
        final packetId = sendResponse['packetId'] as String? ?? 'unknown';
        emit(PaymentPending(packetId: packetId));

        await _repository.runGossip();
        await _repository.runGossip();
        final flush = await _repository.flushBridge();
        final uploads = flush['uploadsAttempted'] as int? ?? 0;
        final List<dynamic> results = flush['results'] as List<dynamic>? ?? [];
        final String outcome = results.isEmpty
            ? 'PENDING'
            : (results.first as Map<String, dynamic>)['outcome'] as String? ??
                'PENDING';

        emit(
          PaymentSuccess(
            referenceId: packetId,
            uploadsAttempted: uploads,
            outcome: outcome,
          ),
        );
      } catch (e) {
        // Revert optimistic updates on error
        _homeBloc.add(LoadAccounts()); // Re-fetch actual balances
        _transactionsBloc.add(TransactionsLoad()); // Re-fetch actual transactions
        emit(PaymentError(e.toString()));
      }
    });
  }

  final UpiRepository _repository;
  final HomeBloc _homeBloc;
  final TransactionsBloc _transactionsBloc;
}
