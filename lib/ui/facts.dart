import 'package:flutter/material.dart';

import 'cover.dart';
import 'theme.dart';

/// What is known, before a decision is made.
class Facts extends StatelessWidget {
  const Facts(this.facts, {super.key});
  final List<String> facts;

  @override
  Widget build(BuildContext context) {
    final style = context.text.bodyMedium!;
    final line = MediaQuery.textScalerOf(context).scale(20);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        for (final fact in facts)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              SizedBox(
                height: line,
                child: Icon(Icons.circle, size: 8, color: context.cover.accent),
              ),
              Expanded(child: Text(fact, style: style)),
            ],
          ),
      ],
    );
  }
}
