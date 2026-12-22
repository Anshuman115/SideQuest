import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../content/side_quest.dart';
import '../ui/palette.dart';
import '../ui/widgets.dart';
import 'architecture_diagram.dart';
import 'concept_screen.dart';

/// Everything a quest teaches, shown after the user has committed to a choice.
class QuestReveal extends StatelessWidget {
  const QuestReveal({super.key, required this.quest, required this.choice});
  final SideQuest quest;
  final QuestOption choice;

  @override
  Widget build(BuildContext context) {
    final tools = quest.referenceTools;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        _ChoiceResult(choice: choice),
        const SizedBox(height: 20),
        AccentPanel(
          label: 'SHORT ANSWER',
          accent: Palette.lime,
          child: Prose(quest.answer),
        ),
        const SizedBox(height: 20),
        AccentPanel(
          label: 'SIMPLE VERSION',
          accent: Palette.sky,
          child: Prose(quest.eli5),
        ),
        _more('HOW IT WORKS', quest.engineering, Palette.amber),
        if (tools.isNotEmpty)
          _more(
            'REFERENCE IMPLEMENTATIONS',
            '${tools.join(' · ')}. Compare their latency, consistency, failure behaviour, and operating cost before choosing one.',
            Palette.amber,
          ),
        ArchitectureDiagram(steps: quest.architecture),
        const SizedBox(height: 22),
        const SectionLabel('HLD KEYWORDS'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final concept in quest.concepts)
              ActionChip(
                label: Text(concept.name),
                tooltip: concept.definition,
                side: BorderSide(
                  color: Color(concept.color).withValues(alpha: .5),
                ),
                backgroundColor: Color(concept.color).withValues(alpha: .12),
                onPressed: () => ConceptScreen.open(context, concept),
              ),
          ],
        ),
        _more('WHEN IT GETS BIG', quest.scaleTwist, Palette.violet),
        _more('WHAT YOU GIVE UP', quest.tradeoff, Palette.pink),
        _more('INTERVIEW CHECK', quest.interviewFollowup, Palette.teal),
        const SizedBox(height: 10),
        Text(
          quest.status.label,
          style: TextStyle(
            fontSize: 10,
            color: Palette.white(.4),
            letterSpacing: 1,
          ),
        ),
        if (quest.sources.isNotEmpty) ...[
          const SizedBox(height: 18),
          const SectionLabel('SOURCES', color: Palette.sky, size: 10),
          const SizedBox(height: 5),
          for (final source in quest.sources)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(source.title, style: const TextStyle(fontSize: 13)),
              trailing: const Icon(Icons.open_in_new, size: 15),
              onTap: () => launchUrl(
                Uri.parse(source.url),
                mode: LaunchMode.externalApplication,
              ),
            ),
        ],
      ],
    );
  }

  Widget _more(String label, String text, Color accent) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: ExpandableAccentPanel(
      label: label,
      accent: accent,
      child: Prose(text),
    ),
  );
}

class _ChoiceResult extends StatelessWidget {
  const _ChoiceResult({required this.choice});
  final QuestOption choice;

  @override
  Widget build(BuildContext context) {
    final color = choice.isCorrect ? Palette.lime : Palette.pink;
    return Panel(
      color: color.withValues(alpha: .09),
      borderColor: color.withValues(alpha: .35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                choice.isCorrect ? Icons.check_circle : Icons.lightbulb,
                color: color,
                size: 19,
              ),
              const SizedBox(width: 8),
              SectionLabel(
                choice.isCorrect ? 'CORRECT' : 'NOT YET',
                color: color,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            choice.label,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 7),
          Text(
            choice.feedback,
            style: TextStyle(height: 1.4, color: Palette.white(.78)),
          ),
        ],
      ),
    );
  }
}
