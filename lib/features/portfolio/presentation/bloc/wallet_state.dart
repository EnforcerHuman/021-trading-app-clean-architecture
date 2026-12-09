import 'package:equatable/equatable.dart';

import '../../domain/entities/wallet.dart';

/// Everything the wallet chip can show.
sealed class WalletState extends Equatable {
  const WalletState();

  @override
  List<Object?> get props => const <Object?>[];
}

/// Nothing has been requested yet.
final class WalletInitial extends WalletState {
  /// Creates the state.
  const WalletInitial();
}

/// The balance is being loaded.
final class WalletLoading extends WalletState {
  /// Creates the state.
  const WalletLoading();
}

/// The balance is known.
final class WalletLoaded extends WalletState {
  /// Creates the state.
  const WalletLoaded(this.wallet);

  /// Current wallet.
  final Wallet wallet;

  @override
  List<Object?> get props => <Object?>[wallet];
}

/// The balance could not be loaded.
final class WalletFailure extends WalletState {
  /// Creates the state with a message ready to show.
  const WalletFailure(this.message);

  /// What to tell the person.
  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
