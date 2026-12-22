import 'package:flutter/material.dart';

import 'theme.dart';

/// What is known, before a decision is made.
class Facts extends StatelessWidget {
  const Facts(this.facts, {super.key});
  final List<String> facts;

  @override
  Widget build(BuildContext context) => facts.isEmpty
      ? const SizedBox.shrink()
      : Container(
          margin: const EdgeInsets.only(top: 20),
          padding: const EdgeInsets.only(left: 14),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: context.colors.edge, width: 2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              for (final fact in facts)
                Text(fact, style: context.text.bodyLarge),
            ],
          ),
        );
}
