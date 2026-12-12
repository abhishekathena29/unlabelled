import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/marker_text.dart';
import '../../../../core/widgets/pill_chip.dart';
import '../../../scan/application/scan_flow.dart';
import '../../../scan/domain/scan_result.dart';
import '../../../scan/domain/verdict.dart';
import '../../application/history_controller.dart';
import '../widgets/scan_tile.dart';

enum _Filter { all, safe, check, avoid }

/// All scans, searchable and filterable. Swipe left to delete.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  _Filter _filter = _Filter.all;
  String _query = '';

  bool _matches(ScanResult r) {
    if (_query.isNotEmpty && !r.productName.toLowerCase().contains(_query.toLowerCase())) return false;
    return switch (_filter) {
      _Filter.all => true,
      _Filter.safe => r.statusVerdict == Verdict.notFlagged,
      _Filter.check => r.statusVerdict == Verdict.hidden,
      _Filter.avoid => r.statusVerdict == Verdict.contains,
    };
  }

  Future<bool> _confirmDelete(ScanResult r) => confirmDialog(
    context,
    title: 'Delete this scan?',
    message: '“${r.productName}” will be removed from your history.',
    confirmLabel: 'Delete',
    destructive: true,
  );

  @override
  Widget build(BuildContext context) {
    final history = context.watch<HistoryController>();
    final items = history.scans.where(_matches).toList();

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Your scans', style: AppTheme.display(size: 32, weight: FontWeight.w800)),
                const SizedBox(height: 6),
                MarkedLine(
                  lead: '${history.scans.length} labels ',
                  marked: 'decoded so far',
                  style: AppTheme.display(size: 15, weight: FontWeight.w500, color: AppColors.inkSoft),
                ),
                const SizedBox(height: 16),
                TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: const InputDecoration(hintText: 'Search your scans…', prefixIcon: Icon(Icons.search_rounded)),
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),
          PillChipBar<_Filter>(
            values: _Filter.values,
            selected: _filter,
            labelOf: (f) => switch (f) {
              _Filter.all => 'All',
              _Filter.safe => 'Safe',
              _Filter.check => 'Check',
              _Filter.avoid => 'Avoid',
            },
            onSelected: (f) => setState(() => _filter = f),
          ),
          Expanded(
            child: history.loading
                ? const Center(child: CircularProgressIndicator())
                : history.error != null
                ? const Center(
                    child: EmptyState(
                      emoji: '⚠️',
                      title: 'Couldn’t load scans',
                      message: 'Check your connection and Firestore setup, then reopen the app.',
                    ),
                  )
                : items.isEmpty
                ? Center(
                    child: SingleChildScrollView(
                      child: EmptyState(
                        emoji: history.scans.isEmpty ? '🥣' : '🔍',
                        title: history.scans.isEmpty ? 'No scans yet' : 'Nothing matches',
                        message: history.scans.isEmpty ? 'Scan a label and it will show up here.' : 'Try a different search or filter.',
                        action: history.scans.isEmpty
                            ? LeafButton(
                                label: 'Scan a label',
                                expand: false,
                                icon: Icons.document_scanner_outlined,
                                onPressed: () => startScan(context),
                              )
                            : null,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(22, 10, 22, 120),
                    itemCount: items.length,
                    itemBuilder: (_, i) {
                      final r = items[i];
                      return Dismissible(
                        key: ValueKey(r.id),
                        direction: DismissDirection.endToStart,
                        confirmDismiss: (_) => _confirmDelete(r),
                        onDismissed: (_) {
                          history.delete(r).catchError((_) {
                            if (context.mounted) showAppSnack(context, 'Couldn’t delete that scan.');
                          });
                        },
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 24),
                          decoration: BoxDecoration(color: AppColors.dangerBg, borderRadius: BorderRadius.circular(24)),
                          child: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
                        ),
                        child: ScanTile(result: r),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
