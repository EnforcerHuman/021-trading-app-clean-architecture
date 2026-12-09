import 'package:equatable/equatable.dart';

import '../../domain/entities/wallet.dart';

/// Everything that can happen to the wallet chip.
sealed class WalletEvent extends Equatable {
  const WalletEvent();

  @override
  List<Object?> get props => const <Object?>[];
}

/// The app started and needs the current balance.
final class WalletStarted extends WalletEvent {
  /// Creates the event.
  const WalletStarted();
}

/// The repository reported a new balance.
final class WalletUpdated extends WalletEvent {
  /// Creates the event.
  const WalletUpdated(this.wallet);

  /// The new wallet.
  final Wallet wallet;

  @override
  List<Object?> get props => <Object?>[wallet];
}

/// The balance stream failed.
final class WalletStreamFailed extends WalletEvent {
  /// Creates the event.
  const WalletStreamFailed();
}
