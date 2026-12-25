import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ai/ai_configuration.dart';
import '../ai/ai_protocol.dart';
import '../ui/cover.dart';
import '../ui/facts.dart';
import '../ui/layout.dart';
import '../ui/theme.dart';
import '../ui/tile.dart';
import 'brief.dart';
import 'design_checker.dart';
import 'design_repository.dart';

/// Write an answer to one part, then compare it with the checklist.
class PartScreen extends ConsumerStatefulWidget {
  const PartScreen(this.brief, this.part, {super.key});
  final Brief brief;
  final Part part;

  @override
  ConsumerState<PartScreen> createState() => _PartScreenState();
}

class _PartScreenState extends ConsumerState<PartScreen> {
  final _answer = TextEditingController();
  late final DesignRepository _designs;
  late final AppLifecycleListener _lifecycle;
  Timer? _saving;
  bool _isComparing = false;
  bool _isChecking = false;
  bool _hasChanged = false;
  String? _error;

  Brief get _brief => widget.brief;
  Task get _task => _brief.tasks[widget.part]!;

  @override
  void initState() {
    super.initState();
    _designs = ref.read(designRepositoryProvider);
    final saved = ref.read(designAnswersProvider).valueOrNull;
    _answer.text = saved?[(_brief.id, widget.part.id)] ?? '';
    _lifecycle = AppLifecycleListener(onInactive: _saveNow);
  }

  @override
  void dispose() {
    _saveNow();
    _lifecycle.dispose();
    _answer.dispose();
    super.dispose();
  }

  void _onChanged() {
    setState(() => _hasChanged = true);
    _saving?.cancel();
    _saving = Timer(const Duration(milliseconds: 600), _saveNow);
  }

  void _saveNow() {
    if (_saving == null) return;
    _saving!.cancel();
    _saving = null;
    _designs.saveAnswer(_brief.id, widget.part, _answer.text.trim());
  }

  Future<void> _checkWithAi(AiConfiguration configuration) async {
    setState(() {
      _isChecking = true;
      _hasChanged = false;
      _error = null;
    });
    try {
      final checks = await ref
          .read(designCheckerProvider)
          .check(_brief, widget.part, _answer.text.trim(), configuration);
      if (_hasChanged) {
        _error = 'You changed your answer while it was read. Check it again.';
      } else {
        for (final (point, check) in checks.indexed) {
          await _designs.saveCheck(_brief.id, widget.part, point, check);
        }
      }
    } on AiException catch (error) {
      _error = error.message;
    }
    if (mounted) setState(() => _isChecking = false);
  }

  @override
  Widget build(BuildContext context) {
    final next = widget.part.index + 1 < Part.values.length
        ? Part.values[widget.part.index + 1]
        : null;
    final isEmpty = _answer.text.trim().isEmpty;
    final checks =
        ref.watch(designChecksProvider((_brief.id, widget.part))).valueOrNull ??
        const {};
    final isComparing = _isComparing || checks.isNotEmpty;
    return CoverTheme(
      domain: _brief.look,
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          title: Text(widget.part.label),
          actions: [
            SheetButton('Brief', sheet: _BriefSheet(_brief)),
            const SizedBox(width: 8),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: ReadingList(
                children: [
                  Para(_task.question, style: context.text.titleLarge, top: 16),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    child: TextField(
                      controller: _answer,
                      minLines: 6,
                      maxLines: null,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: (_) => _onChanged(),
                      decoration: const InputDecoration(
                        hintText:
                            'Notes are fine. Say what you would do and why.',
                      ),
                    ),
                  ),
                  if (isComparing) ..._checklist(checks),
                ],
              ),
            ),
            if (!isComparing)
              ActionBar(
                label: 'Compare with the checklist',
                onPressed: isEmpty
                    ? null
                    : () {
                        FocusScope.of(context).unfocus();
                        setState(() => _isComparing = true);
                      },
              )
            else
              ActionBar(
                label: next == null ? 'Done' : 'Next: ${next.label}',
                onPressed: () => next == null
                    ? Navigator.of(context).pop()
                    : Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (_) => PartScreen(_brief, next),
                        ),
                      ),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _checklist(Map<int, PointCheck> checks) {
    final configuration = ref.watch(aiConfigurationProvider).valueOrNull;
    return [
      const GroupTitle('What a good answer covers'),
      const Para(
        'Tick what yours says. Other designs can be right too.',
        top: 4,
      ),
      const SizedBox(height: 14),
      for (final (index, point) in _task.points.indexed)
        _PointRow(
          point: point,
          check: checks[index],
          onChanged: (isCovered) => _designs.saveCheck(
            _brief.id,
            widget.part,
            index,
            PointCheck(isCovered ? Coverage.covered : Coverage.missing),
          ),
        ),
      if (configuration != null && configuration.isReady)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
          child: OutlinedButton(
            onPressed: _isChecking || _answer.text.trim().isEmpty
                ? null
                : () => _checkWithAi(configuration),
            child: Text(
              _isChecking
                  ? '${configuration.label} is reading it...'
                  : 'Check it with ${configuration.label}',
            ),
          ),
        ),
      if (_error case final error?)
        Para(
          error,
          style: context.text.bodyMedium!.copyWith(color: context.colors.fails),
          top: 8,
        ),
    ];
  }
}

class _PointRow extends StatelessWidget {
  const _PointRow({
    required this.point,
    required this.check,
    required this.onChanged,
  });

  final Point point;
  final PointCheck? check;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final coverage = check?.coverage;
    final note = check?.note;
    final text = context.text;
    return Semantics(
      checked: coverage == Coverage.covered,
      child: Tile(
        onTap: () => onChanged(coverage != Coverage.covered),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(switch (coverage) {
                Coverage.covered => Icons.check_box_outlined,
                Coverage.partly => Icons.indeterminate_check_box_outlined,
                _ => Icons.check_box_outline_blank,
              }, applyTextScaling: true),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 4,
                  children: [
                    Text(
                      point.text,
                      style: text.bodyLarge!.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(point.why, style: text.bodySmall),
                    if (note != null)
                      Text(
                        '${coverage!.label}. $note',
                        style: text.bodyMedium!.copyWith(
                          color: switch (coverage) {
                            Coverage.covered => context.colors.fits,
                            Coverage.partly => context.colors.costs,
                            Coverage.missing => context.colors.fails,
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BriefSheet extends StatelessWidget {
  const _BriefSheet(this.brief);
  final Brief brief;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(
      20,
      0,
      20,
      32 + MediaQuery.paddingOf(context).bottom,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(brief.story, style: context.text.headlineSmall),
        const SizedBox(height: 20),
        Facts(brief.facts),
      ],
    ),
  );
}
