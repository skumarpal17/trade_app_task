import 'package:flutter/material.dart';
import 'package:trade_app_task/features/markets/presentation/screens/markets_screen.dart';
import 'package:trade_app_task/features/trading/presentation/screens/portfolio_screen.dart';
import 'package:trade_app_task/features/trading/presentation/widgets/order_ticket_sheet.dart';
import 'package:trade_app_task/features/watchlist/presentation/screens/watchlist_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _openOrderTicket(String symbol) => showOrderTicket(context, symbol: symbol);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          WatchlistScreen(onStockTap: _openOrderTicket),
          MarketsScreen(onStockTap: _openOrderTicket),
          const PortfolioScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Watchlist',
          ),
          NavigationDestination(
            icon: Icon(Icons.show_chart),
            label: 'Markets',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Portfolio',
          ),
        ],
      ),
    );
  }
}
