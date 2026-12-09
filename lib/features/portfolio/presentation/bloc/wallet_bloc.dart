import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/either_extensions.dart';
import '../../../../core/utils/failure_messages.dart';
import '../../domain/entities/wallet.dart';
import '../../domain/usecases/get_wallet.dart';
import '../../domain/usecases/watch_wallet.dart';
import 'wallet_event.dart';
import 'wallet_state.dart';

/// Keeps the cash balance current for the app bar and the trade ticket.
@injectable
class WalletBloc extends Bloc<WalletEvent, WalletState> {
  /// Creates the bloc.
  WalletBloc(this._getWallet, this._watchWallet) : super(const WalletInitial()) {
    on<WalletStarted>(_onStarted);
    on<WalletUpdated>(_onUpdated);
    on<WalletStreamFailed>(_onStreamFailed);
  }

  final GetWallet _getWallet;
  final WatchWallet _watchWallet;

  StreamSubscription<Wallet>? _subscription;

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }

  Future<void> _onStarted(WalletStarted event, Emitter<WalletState> emit) async {
    emit(const WalletLoading());
    final result = await _getWallet(const NoParams());
    if (isClosed) return;

    final failure = result.leftOrNull;
    if (failure != null) {
      emit(WalletFailure(FailureMessages.of(failure)));
      return;
    }
    emit(WalletLoaded(result.rightOrNull!));
    _subscription ??= _watchWallet(const NoParams()).listen(
      (Wallet wallet) => add(WalletUpdated(wallet)),
      onError: (Object error, StackTrace stackTrace) => add(const WalletStreamFailed()),
    );
  }

  Future<void> _onUpdated(WalletUpdated event, Emitter<WalletState> emit) async {
    if (state is WalletLoaded) emit(WalletLoaded(event.wallet));
  }

  Future<void> _onStreamFailed(WalletStreamFailed event, Emitter<WalletState> emit) async {
    emit(const WalletFailure(AppStrings.errorStorage));
  }
}
