import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ui/cover.dart';
import '../ui/cover_page.dart';
import '../ui/facts.dart';
import '../ui/layout.dart';
import '../ui/theme.dart';
import 'brief.dart';
import 'briefs.dart';
import 'design_repository.dart';
import 'part_screen.dart';

Future<void> openPractice(BuildContext context) => Navigator.of(
  context,
).push(MaterialPageRoute(builder: (_) => const PracticeScreen()));

class PracticeScreen extends ConsumerWidget {
  const PracticeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final answers = ref.watch(designAnswersProvider).valueOrNull ?? const {};
    return Scaffold(
      appBar: AppBar(titleSpacing: 0, title: const Text('Practice a design')),
      body: ReadingList(
        children: [
          const Para(
            'Pick a product and design it in five short parts. Write first, '
            'then compare your answer with a checklist.',
            top: 8,
          ),
          const SizedBox(height: 16),
          for (final brief in briefs)
            LinkRow(
              title: brief.title,
              detail: brief.story,
              domain: brief.look,
              status: switch (Part.values
                  .where((part) => answers.containsKey((brief.id, part.id)))
                  .length) {
                0 => null,
                final written => '$written of ${Part.values.length}',
              },
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => BriefScreen(brief))),
            ),
        ],
      ),
    );
  }
}

class BriefScreen extends ConsumerWidget {
  const BriefScreen(this.brief, {super.key});
  final Brief brief;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final answers = ref.watch(designAnswersProvider).valueOrNull ?? const {};
    return CoverTheme(
      domain: brief.look,
      child: Scaffold(
        appBar: AppBar(titleSpacing: 0, title: Text(brief.title)),
        body: CoverPage(
          top: [CoverText(brief.story, style: context.text.headlineSmall)],
          sheet: [
            Padding(padding: sideMargin, child: Facts(brief.facts)),
            const SizedBox(height: 24),
            for (final part in Part.values)
              LinkRow(
                title: part.label,
                detail: brief.tasks[part]!.question,
                status: answers.containsKey((brief.id, part.id))
                    ? 'Written'
                    : null,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => PartScreen(brief, part)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
