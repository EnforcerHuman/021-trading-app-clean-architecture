// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

import '../../features/market/data/datasources/market_feed_data_source.dart'
    as _i372;
import '../../features/market/data/datasources/mock_market_feed_data_source.dart'
    as _i1071;
import '../../features/market/data/repositories/market_repository_impl.dart'
    as _i521;
import '../../features/market/domain/repositories/market_repository.dart'
    as _i881;
import '../../features/market/domain/usecases/get_stocks.dart' as _i369;
import '../../features/market/domain/usecases/get_tick_rate.dart' as _i431;
import '../../features/market/domain/usecases/set_tick_rate.dart' as _i38;
import '../../features/market/domain/usecases/watch_quote.dart' as _i480;
import '../../features/market/domain/usecases/watch_tick_rate.dart' as _i993;
import '../../features/market/presentation/bloc/market_bloc.dart' as _i1064;
import '../../features/portfolio/data/datasources/portfolio_local_data_source.dart'
    as _i497;
import '../../features/portfolio/data/datasources/shared_preferences_portfolio_local_data_source.dart'
    as _i754;
import '../../features/portfolio/data/repositories/portfolio_repository_impl.dart'
    as _i452;
import '../../features/portfolio/domain/repositories/portfolio_repository.dart'
    as _i965;
import '../../features/portfolio/domain/usecases/get_holdings.dart' as _i349;
import '../../features/portfolio/domain/usecases/get_order_by_id.dart' as _i532;
import '../../features/portfolio/domain/usecases/get_orders.dart' as _i102;
import '../../features/portfolio/domain/usecases/get_wallet.dart' as _i752;
import '../../features/portfolio/domain/usecases/place_order.dart' as _i442;
import '../../features/portfolio/domain/usecases/validate_order_quantity.dart'
    as _i413;
import '../../features/portfolio/domain/usecases/watch_holdings.dart' as _i515;
import '../../features/portfolio/domain/usecases/watch_orders.dart' as _i69;
import '../../features/portfolio/domain/usecases/watch_positions.dart' as _i774;
import '../../features/portfolio/domain/usecases/watch_wallet.dart' as _i835;
import '../../features/portfolio/presentation/bloc/confirmation_cubit.dart'
    as _i823;
import '../../features/portfolio/presentation/bloc/holdings_bloc.dart' as _i315;
import '../../features/portfolio/presentation/bloc/orders_bloc.dart' as _i308;
import '../../features/portfolio/presentation/bloc/ticket_bloc.dart' as _i975;
import '../../features/portfolio/presentation/bloc/wallet_bloc.dart' as _i941;
import '../../features/watchlist/data/datasources/shared_preferences_watchlist_local_data_source.dart'
    as _i684;
import '../../features/watchlist/data/datasources/watchlist_local_data_source.dart'
    as _i371;
import '../../features/watchlist/data/repositories/watchlist_repository_impl.dart'
    as _i967;
import '../../features/watchlist/domain/repositories/watchlist_repository.dart'
    as _i974;
import '../../features/watchlist/domain/usecases/add_stock_to_watchlist.dart'
    as _i492;
import '../../features/watchlist/domain/usecases/create_watchlist.dart'
    as _i535;
import '../../features/watchlist/domain/usecases/delete_watchlist.dart'
    as _i279;
import '../../features/watchlist/domain/usecases/get_watchlists.dart' as _i1021;
import '../../features/watchlist/domain/usecases/remove_stock_from_watchlist.dart'
    as _i970;
import '../../features/watchlist/domain/usecases/rename_watchlist.dart'
    as _i317;
import '../../features/watchlist/domain/usecases/reorder_watchlist_stocks.dart'
    as _i649;
import '../../features/watchlist/presentation/bloc/watchlist_bloc.dart'
    as _i767;
import '../network/network_info.dart' as _i932;
import '../utils/clock.dart' as _i76;
import '../utils/id_generator.dart' as _i399;
import 'app_module.dart' as _i461;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final appModule = _$AppModule();
    await gh.factoryAsync<_i460.SharedPreferences>(
      () => appModule.sharedPreferences,
      preResolve: true,
    );
    gh.factory<_i413.ValidateOrderQuantity>(
      () => const _i413.ValidateOrderQuantity(),
    );
    gh.lazySingleton<_i932.NetworkInfo>(
      () => const _i932.AlwaysOnlineNetworkInfo(),
    );
    gh.lazySingleton<_i76.Clock>(() => const _i76.SystemClock());
    gh.lazySingleton<_i371.WatchlistLocalDataSource>(
      () => _i684.SharedPreferencesWatchlistLocalDataSource(
        gh<_i460.SharedPreferences>(),
      ),
    );
    gh.lazySingleton<_i974.WatchlistRepository>(
      () => _i967.WatchlistRepositoryImpl(gh<_i371.WatchlistLocalDataSource>()),
    );
    gh.lazySingleton<_i497.PortfolioLocalDataSource>(
      () => _i754.SharedPreferencesPortfolioLocalDataSource(
        gh<_i460.SharedPreferences>(),
      ),
    );
    gh.lazySingleton<_i399.IdGenerator>(() => _i399.TimestampIdGenerator());
    gh.factory<_i535.CreateWatchlist>(
      () => _i535.CreateWatchlist(
        gh<_i974.WatchlistRepository>(),
        gh<_i399.IdGenerator>(),
      ),
    );
    gh.lazySingleton<_i965.PortfolioRepository>(
      () => _i452.PortfolioRepositoryImpl(gh<_i497.PortfolioLocalDataSource>()),
    );
    gh.lazySingleton<_i372.MarketFeedDataSource>(
      () => _i1071.MockMarketFeedDataSource(seed: gh<int>()),
    );
    gh.factory<_i492.AddStockToWatchlist>(
      () => _i492.AddStockToWatchlist(gh<_i974.WatchlistRepository>()),
    );
    gh.factory<_i279.DeleteWatchlist>(
      () => _i279.DeleteWatchlist(gh<_i974.WatchlistRepository>()),
    );
    gh.factory<_i1021.GetWatchlists>(
      () => _i1021.GetWatchlists(gh<_i974.WatchlistRepository>()),
    );
    gh.factory<_i970.RemoveStockFromWatchlist>(
      () => _i970.RemoveStockFromWatchlist(gh<_i974.WatchlistRepository>()),
    );
    gh.factory<_i317.RenameWatchlist>(
      () => _i317.RenameWatchlist(gh<_i974.WatchlistRepository>()),
    );
    gh.factory<_i649.ReorderWatchlistStocks>(
      () => _i649.ReorderWatchlistStocks(gh<_i974.WatchlistRepository>()),
    );
    gh.lazySingleton<_i881.MarketRepository>(
      () => _i521.MarketRepositoryImpl(
        gh<_i372.MarketFeedDataSource>(),
        gh<_i932.NetworkInfo>(),
      ),
    );
    gh.factory<_i369.GetStocks>(
      () => _i369.GetStocks(gh<_i881.MarketRepository>()),
    );
    gh.factory<_i431.GetTickRate>(
      () => _i431.GetTickRate(gh<_i881.MarketRepository>()),
    );
    gh.factory<_i38.SetTickRate>(
      () => _i38.SetTickRate(gh<_i881.MarketRepository>()),
    );
    gh.factory<_i480.WatchQuote>(
      () => _i480.WatchQuote(gh<_i881.MarketRepository>()),
    );
    gh.factory<_i993.WatchTickRate>(
      () => _i993.WatchTickRate(gh<_i881.MarketRepository>()),
    );
    gh.factory<_i349.GetHoldings>(
      () => _i349.GetHoldings(gh<_i965.PortfolioRepository>()),
    );
    gh.factory<_i532.GetOrderById>(
      () => _i532.GetOrderById(gh<_i965.PortfolioRepository>()),
    );
    gh.factory<_i102.GetOrders>(
      () => _i102.GetOrders(gh<_i965.PortfolioRepository>()),
    );
    gh.factory<_i752.GetWallet>(
      () => _i752.GetWallet(gh<_i965.PortfolioRepository>()),
    );
    gh.factory<_i515.WatchHoldings>(
      () => _i515.WatchHoldings(gh<_i965.PortfolioRepository>()),
    );
    gh.factory<_i69.WatchOrders>(
      () => _i69.WatchOrders(gh<_i965.PortfolioRepository>()),
    );
    gh.factory<_i835.WatchWallet>(
      () => _i835.WatchWallet(gh<_i965.PortfolioRepository>()),
    );
    gh.factory<_i767.WatchlistBloc>(
      () => _i767.WatchlistBloc(
        gh<_i1021.GetWatchlists>(),
        gh<_i369.GetStocks>(),
        gh<_i535.CreateWatchlist>(),
        gh<_i317.RenameWatchlist>(),
        gh<_i279.DeleteWatchlist>(),
        gh<_i492.AddStockToWatchlist>(),
        gh<_i970.RemoveStockFromWatchlist>(),
        gh<_i649.ReorderWatchlistStocks>(),
      ),
    );
    gh.factory<_i308.OrdersBloc>(
      () => _i308.OrdersBloc(gh<_i102.GetOrders>(), gh<_i69.WatchOrders>()),
    );
    gh.factory<_i941.WalletBloc>(
      () => _i941.WalletBloc(gh<_i752.GetWallet>(), gh<_i835.WatchWallet>()),
    );
    gh.factory<_i823.ConfirmationCubit>(
      () => _i823.ConfirmationCubit(gh<_i532.GetOrderById>()),
    );
    gh.factory<_i442.PlaceOrder>(
      () => _i442.PlaceOrder(
        gh<_i413.ValidateOrderQuantity>(),
        gh<_i965.PortfolioRepository>(),
        gh<_i881.MarketRepository>(),
        gh<_i399.IdGenerator>(),
        gh<_i76.Clock>(),
      ),
    );
    gh.factory<_i774.WatchPositions>(
      () => _i774.WatchPositions(
        gh<_i965.PortfolioRepository>(),
        gh<_i881.MarketRepository>(),
      ),
    );
    gh.factory<_i975.TicketBloc>(
      () => _i975.TicketBloc(
        gh<_i480.WatchQuote>(),
        gh<_i752.GetWallet>(),
        gh<_i835.WatchWallet>(),
        gh<_i413.ValidateOrderQuantity>(),
        gh<_i442.PlaceOrder>(),
      ),
    );
    gh.factory<_i1064.MarketBloc>(
      () => _i1064.MarketBloc(
        gh<_i369.GetStocks>(),
        gh<_i431.GetTickRate>(),
        gh<_i993.WatchTickRate>(),
        gh<_i38.SetTickRate>(),
        gh<_i480.WatchQuote>(),
      ),
    );
    gh.factory<_i315.HoldingsBloc>(
      () => _i315.HoldingsBloc(gh<_i774.WatchPositions>()),
    );
    return this;
  }
}

class _$AppModule extends _i461.AppModule {}
