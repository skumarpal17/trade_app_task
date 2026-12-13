import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_app_task/core/market_data/presentation/widgets/live_stock_tile.dart';
import 'package:trade_app_task/core/theme/app_colors.dart';
import 'package:trade_app_task/features/watchlist/domain/entities/watchlist.dart';
import 'package:trade_app_task/features/watchlist/presentation/providers/watchlist_providers.dart';
import 'package:trade_app_task/features/watchlist/presentation/widgets/stock_picker_sheet.dart';
import 'package:trade_app_task/features/watchlist/presentation/widgets/watchlist_name_dialog.dart';
import 'package:trade_app_task/features/watchlist/presentation/widgets/watchlist_selector.dart';

enum _MenuAction { create, rename, delete }

class WatchlistScreen extends ConsumerWidget {
  const WatchlistScreen({super.key, required this.onStockTap});

  final ValueChanged<String> onStockTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(watchlistProvider);
    final selected = state.selected;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Watchlist'),
        actions: [
          PopupMenuButton<_MenuAction>(
            onSelected: (action) => _onMenuAction(context, ref, action),
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: _MenuAction.create,
                child: Text('New watchlist'),
              ),
              if (selected != null) ...[
                const PopupMenuItem(
                  value: _MenuAction.rename,
                  child: Text('Rename'),
                ),
                const PopupMenuItem(
                  value: _MenuAction.delete,
                  child: Text('Delete'),
                ),
              ],
            ],
          ),
        ],
        bottom: state.watchlists.isEmpty
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(52),
                child: WatchlistSelector(
                  watchlists: state.watchlists,
                  selectedId: selected?.id,
                  onSelected: ref.read(watchlistProvider.notifier).select,
                  onCreate: () => _create(context, ref),
                ),
              ),
      ),
      body: selected == null
          ? _EmptyMessage(
              message: 'No watchlists yet',
              actionLabel: 'Create watchlist',
              onAction: () => _create(context, ref),
            )
          : selected.symbols.isEmpty
              ? _EmptyMessage(
                  message: '${selected.name} is empty',
                  actionLabel: 'Add stocks',
                  onAction: () =>
                      showStockPicker(context, watchlistId: selected.id),
                )
              : _WatchlistStocks(watchlist: selected, onStockTap: onStockTap),
      floatingActionButton: selected == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => showStockPicker(context, watchlistId: selected.id),
              icon: const Icon(Icons.add),
              label: const Text('Add stocks'),
            ),
    );
  }

  Future<void> _onMenuAction(
    BuildContext context,
    WidgetRef ref,
    _MenuAction action,
  ) async {
    switch (action) {
      case _MenuAction.create:
        await _create(context, ref);
      case _MenuAction.rename:
        await _rename(context, ref);
      case _MenuAction.delete:
        await _delete(context, ref);
    }
  }

  List<String> _existingNames(WidgetRef ref) =>
      ref.read(watchlistProvider).watchlists.map((w) => w.name).toList();

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final name = await showWatchlistNameDialog(
      context,
      title: 'New watchlist',
      existingNames: _existingNames(ref),
    );
    if (name != null) ref.read(watchlistProvider.notifier).create(name);
  }

  Future<void> _rename(BuildContext context, WidgetRef ref) async {
    final selected = ref.read(watchlistProvider).selected;
    if (selected == null) return;

    final name = await showWatchlistNameDialog(
      context,
      title: 'Rename watchlist',
      existingNames: _existingNames(ref),
      initialName: selected.name,
    );
    if (name != null) {
      ref.read(watchlistProvider.notifier).rename(selected.id, name);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final selected = ref.read(watchlistProvider).selected;
    if (selected == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete watchlist?'),
        content: Text('"${selected.name}" and its stocks will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.down),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      ref.read(watchlistProvider.notifier).delete(selected.id);
    }
  }
}

class _WatchlistStocks extends ConsumerWidget {
  const _WatchlistStocks({required this.watchlist, required this.onStockTap});

  final Watchlist watchlist;
  final ValueChanged<String> onStockTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(watchlistProvider.notifier);
    final symbols = watchlist.symbols;

    return ReorderableListView.builder(
      buildDefaultDragHandles: false,
      padding: const EdgeInsets.only(bottom: 88), 
      itemCount: symbols.length,
      onReorder: (oldIndex, newIndex) =>
          notifier.reorder(watchlist.id, oldIndex, newIndex),
      itemBuilder: (context, index) {
        final symbol = symbols[index];

        return Dismissible(
          key: ValueKey('${watchlist.id}-$symbol'),
          direction: DismissDirection.endToStart,
          background: Container(
            color: AppColors.down,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: const Icon(Icons.delete_outline, color: Colors.white),
          ),
          onDismissed: (_) {
            notifier.removeSymbol(watchlist.id, symbol);
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text('$symbol removed from ${watchlist.name}'),
                  action: SnackBarAction(
                    label: 'Undo',
                    onPressed: () =>
                        notifier.insertSymbol(watchlist.id, symbol, index),
                  ),
                ),
              );
          },
          child: LiveStockTile(
            symbol: symbol,
            leading: ReorderableDragStartListener(
              index: index,
              child: const Icon(Icons.drag_handle),
            ),
            onTap: () => onStockTap(symbol),
          ),
        );
      },
    );
  }
}

class _EmptyMessage extends StatelessWidget {
  const _EmptyMessage({
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: onAction, child: Text(actionLabel)),
        ],
      ),
    );
  }
}
