import 'package:flutter/material.dart';

class ArchitectureStep {
  const ArchitectureStep(this.name, this.role);
  final String name;
  final String role;
}

class ArchitectureDiagram extends StatelessWidget {
  const ArchitectureDiagram({super.key, required this.steps});
  final List<ArchitectureStep> steps;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 20),
    padding: const EdgeInsets.all(17),
    decoration: BoxDecoration(
      color: const Color(0xFF191E1A),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ARCHITECTURE',
          style: TextStyle(
            color: Color(0xFF69E3C5),
            fontSize: 11,
            letterSpacing: 1.1,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Simplified teaching flow. Tap a component to see its role.',
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withValues(alpha: .5),
          ),
        ),
        const SizedBox(height: 12),
        ...steps.asMap().entries.expand(
          (entry) => [
            _Node(step: entry.value),
            if (entry.key != steps.length - 1)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 3),
                child: Icon(Icons.south, size: 18, color: Color(0xFF69E3C5)),
              ),
          ],
        ),
      ],
    ),
  );
}

class _Node extends StatelessWidget {
  const _Node({required this.step});
  final ArchitectureStep step;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '${step.name}. ${step.role}',
    child: InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => showModalBottomSheet<void>(
        context: context,
        backgroundColor: const Color(0xFF191E1A),
        builder: (context) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  step.role,
                  style: TextStyle(
                    height: 1.45,
                    color: Colors.white.withValues(alpha: .78),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      child: Ink(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        decoration: BoxDecoration(
          color: const Color(0xFF222A24),
          border: Border.all(
            color: const Color(0xFF69E3C5).withValues(alpha: .34),
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                step.name,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const Icon(Icons.info_outline, size: 15, color: Color(0xFF69E3C5)),
          ],
        ),
      ),
    ),
  );
}
