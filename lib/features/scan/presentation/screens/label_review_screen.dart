import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/cards.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/marker_text.dart';
import '../../../../core/widgets/plate.dart';
import '../../data/sample_labels.dart';
import '../../domain/product_kind.dart';
import '../../domain/scan_result.dart';
import 'analysis_screen.dart';

/// Check-and-correct step between capture and analysis. OCR is never
/// perfect, and on a label a single misread word matters.
class LabelReviewScreen extends StatefulWidget {
  const LabelReviewScreen({
    super.key,
    required this.source,
    this.initialText = '',
    this.initialName = '',
    this.initialKind,
    this.imagePath,
  });

  final ScanSource source;
  final String initialText;
  final String initialName;
  final ProductKind? initialKind;
  final String? imagePath;

  @override
  State<LabelReviewScreen> createState() => _LabelReviewScreenState();
}

class _LabelReviewScreenState extends State<LabelReviewScreen> {
  /// Remembered for the rest of the app session.
  static bool _lastSaveChoice = true;

  late final _name = TextEditingController(text: widget.initialName);
  late final _text = TextEditingController(text: widget.initialText);
  late ProductKind _kind = widget.initialKind ?? productKinds.first;
  bool _save = _lastSaveChoice;

  bool get _fromPhoto => widget.imagePath != null;

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    _text.dispose();
    super.dispose();
  }

  void _decode() {
    FocusScope.of(context).unfocus();
    final name = _name.text.trim().isEmpty ? 'Unnamed ${_kind.label.toLowerCase()}' : _name.text.trim();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => AnalysisScreen(productName: name, text: _text.text.trim(), kind: _kind, source: widget.source, save: _save),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canDecode = _text.text.trim().length >= 3;
    return AppScaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Center(
            child: RoundIconButton(icon: Icons.chevron_left_rounded, size: 40, onPressed: () => Navigator.pop(context)),
          ),
        ),
        leadingWidth: 64,
        title: Text(_fromPhoto ? 'Check the label' : 'Add ingredients'),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
                children: [
                  Row(
                    children: [
                      Plate(emoji: _kind.emoji, tint: _kind.tint, size: 86),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _fromPhoto ? 'Here’s what\nwe read' : 'What’s on\nthe label?',
                              style: AppTheme.display(size: 26, weight: FontWeight.w800),
                            ),
                            const SizedBox(height: 6),
                            MarkedLine(
                              lead: _fromPhoto ? 'fix anything that ' : 'paste it or ',
                              marked: _fromPhoto ? 'looks off' : 'type it in',
                              style: AppTheme.display(size: 14, weight: FontWeight.w500, color: AppColors.inkSoft),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (_fromPhoto) ...[
                    const SizedBox(height: 18),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.file(File(widget.imagePath!), height: 150, width: double.infinity, fit: BoxFit.cover),
                    ),
                  ],
                  const SizedBox(height: 22),
                  AppTextField(
                    label: 'Product name',
                    controller: _name,
                    hint: 'e.g. Masala noodles',
                    textCapitalization: TextCapitalization.sentences,
                  ),
                  const SizedBox(height: 18),
                  Text('  What kind of food?', style: AppTheme.display(size: 14, weight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 74,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: productKinds.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (_, i) {
                        final k = productKinds[i];
                        final sel = k == _kind;
                        return GestureDetector(
                          onTap: () => setState(() => _kind = k),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            width: 64,
                            decoration: BoxDecoration(
                              color: sel ? AppColors.primary : AppColors.surface,
                              borderRadius: AppShapes.leaf(18),
                              border: Border.all(color: sel ? AppColors.primary : AppColors.border),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(k.emoji, style: const TextStyle(fontSize: 24)),
                                const SizedBox(height: 4),
                                Text(
                                  k.label,
                                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: sel ? Colors.white : AppColors.ink),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 18),
                  AppTextField(
                    label: 'Ingredients',
                    controller: _text,
                    hint: 'Ingredients: rice flour, sugar, malt extract, …',
                    minLines: 6,
                    maxLines: 14,
                    keyboardType: TextInputType.multiline,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                  if (_text.text.isEmpty) ...[
                    const SectionHeader(lead: 'Or try a ', marked: 'sample'),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final s in sampleLabels)
                          ActionChip(
                            backgroundColor: AppColors.surface,
                            side: const BorderSide(color: AppColors.border),
                            shape: RoundedRectangleBorder(borderRadius: AppShapes.leaf(14)),
                            avatar: Text(s.kind.emoji),
                            label: Text(s.name),
                            onPressed: () => setState(() {
                              _name.text = s.name;
                              _text.text = s.text;
                              _kind = s.kind;
                            }),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 18),
                  const Disclaimer(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 14, 0),
              child: Row(
                children: [
                  const Icon(Icons.history_rounded, size: 20, color: AppColors.inkSoft),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text('Save to my history', style: TextStyle(fontSize: 14, color: AppColors.inkSoft)),
                  ),
                  Switch(value: _save, onChanged: (v) => setState(() => _save = _lastSaveChoice = v)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 4, 22, 12),
              child: LeafButton(label: 'Decode label', icon: Icons.auto_awesome_rounded, onPressed: canDecode ? _decode : null),
            ),
          ],
        ),
      ),
    );
  }
}
