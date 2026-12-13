import 'package:flutter/material.dart';
import 'package:trade_app_task/features/watchlist/domain/entities/watchlist.dart';

class WatchlistSelector extends StatelessWidget {
  const WatchlistSelector({
    super.key,
    required this.watchlists,
    required this.selectedId,
    required this.onSelected,
    required this.onCreate,
  });

  final List<Watchlist> watchlists;
  final String? selectedId;
  final ValueChanged<String> onSelected;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        children: [
          for (final watchlist in watchlists)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text('${watchlist.name} (${watchlist.symbols.length})'),
                selected: watchlist.id == selectedId,
                onSelected: (_) => onSelected(watchlist.id),
              ),
            ),
          ActionChip(
            avatar: const Icon(Icons.add, size: 18),
            label: const Text('New'),
            onPressed: onCreate,
          ),
        ],
      ),
    );
  }
}
