import 'package:flutter/material.dart';

import '../content/quest.dart';
import '../ui/cover.dart';
import '../ui/cover_page.dart';
import '../ui/facts.dart';
import '../ui/layout.dart';
import '../ui/option_row.dart';
import '../ui/theme.dart';
import 'quest_flow.dart';

/// The story, what is known, and the choices.
class DecisionPage extends StatelessWidget {
  const DecisionPage({
    required this.scene,
    required this.attempt,
    required this.selected,
    required this.onSelect,
    required this.onAnswer,
    this.notice,
    super.key,
  });

  final Scene scene;

  /// Changes the order of the choices.
  final int attempt;
  final Choice? selected;
  final ValueChanged<Choice> onSelect;
  final void Function([Choice?]) onAnswer;
  final String? notice;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: CoverPage(
          beside: notice == null
              ? null
              : CoverText(notice!, style: context.text.bodyMedium),
          top: [CoverText(scene.story, style: context.text.headlineSmall)],
          sheet: [
            if (scene.facts.isNotEmpty) ...[
              Padding(padding: sideMargin, child: Facts(scene.facts)),
              const SizedBox(height: 16),
            ],
            GroupTitle(scene.question, top: 0),
            const SizedBox(height: 10),
            for (final choice in scene.inOrder(attempt))
              OptionRow(
                label: choice.text,
                isSelected: choice == selected,
                onTap: () => onSelect(choice),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => onAnswer(dontKnow),
                  child: Text(dontKnow.text),
                ),
              ),
            ),
          ],
        ),
      ),
      ActionBar(
        label: selected == null ? 'Choose an answer' : 'See what happens',
        onPressed: selected == null ? null : onAnswer,
      ),
    ],
  );
}
