import "package:flutter/material.dart";

class StepProgressIndicator extends StatelessWidget {
  const StepProgressIndicator({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    required this.completedSteps,
  });

  final int currentStep;
  final int totalSteps;
  final Set<int> completedSteps;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalSteps, (index) {
        final isCompleted = completedSteps.contains(index);
        final isCurrent = index == currentStep;

        return Row(
          children: [
            Container(
              width: isCurrent ? 12 : 8,
              height: isCurrent ? 12 : 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCompleted || isCurrent
                    ? const Color(0xFFFF6B35)
                    : scheme.outlineVariant,
              ),
            ),
            if (index < totalSteps - 1)
              Container(
                width: 24,
                height: 2,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                color: completedSteps.contains(index)
                    ? const Color(0xFFFF6B35)
                    : scheme.outlineVariant,
              ),
          ],
        );
      }),
    );
  }
}
