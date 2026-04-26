import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/mesh_models.dart';
import '../../../data/repositories/upi_repository.dart';

sealed class MeshEvent extends Equatable {
  const MeshEvent();

  @override
  List<Object?> get props => [];
}

class LoadMeshState extends MeshEvent {}

class InjectPayment extends MeshEvent {
  const InjectPayment({
    required this.senderVpa,
    required this.receiverVpa,
    required this.amount,
    required this.pin,
  });

  final String senderVpa;
  final String receiverVpa;
  final double amount;
  final String pin;

  @override
  List<Object?> get props => [senderVpa, receiverVpa, amount, pin];
}

class RunGossip extends MeshEvent {}

class FlushBridge extends MeshEvent {}

sealed class MeshState extends Equatable {
  const MeshState();

  @override
  List<Object?> get props => [];
}

class MeshInitial extends MeshState {}

class MeshLoading extends MeshState {}

class MeshPending extends MeshState {
  const MeshPending(this.info, this.meshState);

  final String info;
  final MeshStateModel? meshState;

  @override
  List<Object?> get props => [info, meshState];
}

class MeshSuccess extends MeshState {
  const MeshSuccess({
    required this.info,
    required this.meshState,
  });

  final String info;
  final MeshStateModel meshState;

  @override
  List<Object?> get props => [info, meshState];
}

class MeshError extends MeshState {
  const MeshError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class MeshBloc extends Bloc<MeshEvent, MeshState> {
  MeshBloc({required UpiRepository repository})
      : _repository = repository,
        super(MeshInitial()) {
    on<LoadMeshState>((event, emit) async {
      emit(MeshLoading());
      try {
        final state = await _repository.loadMeshState();
        emit(MeshSuccess(info: 'mesh_loaded', meshState: state));
      } catch (e) {
        emit(MeshError(e.toString()));
      }
    });
    on<InjectPayment>((event, emit) async {
      try {
        emit(const MeshPending('injecting', null));
        await _repository.injectPayment(
          senderVpa: event.senderVpa,
          receiverVpa: event.receiverVpa,
          amount: event.amount,
          pin: event.pin,
        );
        final state = await _repository.loadMeshState();
        emit(MeshSuccess(info: 'packet_injected', meshState: state));
      } catch (e) {
        emit(MeshError(e.toString()));
      }
    });
    on<RunGossip>((event, emit) async {
      try {
        emit(const MeshPending('gossip_running', null));
        await _repository.runGossip();
        final state = await _repository.loadMeshState();
        emit(MeshSuccess(info: 'gossip_complete', meshState: state));
      } catch (e) {
        emit(MeshError(e.toString()));
      }
    });
    on<FlushBridge>((event, emit) async {
      try {
        emit(const MeshPending('uploading', null));
        await _repository.flushBridge();
        final state = await _repository.loadMeshState();
        emit(MeshSuccess(info: 'flush_complete', meshState: state));
      } catch (e) {
        emit(MeshError(e.toString()));
      }
    });
  }

  final UpiRepository _repository;
}
