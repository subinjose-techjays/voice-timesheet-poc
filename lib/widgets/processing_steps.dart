import 'package:flutter/material.dart';

enum ProcessingStepStatus {
  pending,
  inProgress,
  completed,
}

class ProcessingStep {
  final String title;
  final IconData icon;
  final ProcessingStepStatus status;

  const ProcessingStep({
    required this.title,
    required this.icon,
    this.status = ProcessingStepStatus.pending,
  });

  ProcessingStep copyWith({ProcessingStepStatus? status}) {
    return ProcessingStep(
      title: title,
      icon: icon,
      status: status ?? this.status,
    );
  }
}

class ProcessingStepsWidget extends StatelessWidget {
  final List<ProcessingStep> steps;

  const ProcessingStepsWidget({
    super.key,
    required this.steps,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: steps.asMap().entries.map((entry) {
        final index = entry.key;
        final step = entry.value;
        final isLast = index == steps.length - 1;

        return _StepItem(
          step: step,
          isLast: isLast,
          stepNumber: index + 1,
        );
      }).toList(),
    );
  }
}

class _StepItem extends StatelessWidget {
  final ProcessingStep step;
  final bool isLast;
  final int stepNumber;

  const _StepItem({
    required this.step,
    required this.isLast,
    required this.stepNumber,
  });

  @override
  Widget build(BuildContext context) {
    final Color primaryColor;
    final Color bgColor;
    final IconData statusIcon;

    switch (step.status) {
      case ProcessingStepStatus.completed:
        primaryColor = const Color(0xFF2D8F4E);
        bgColor = primaryColor.withValues(alpha: 0.15);
        statusIcon = Icons.check_circle;
        break;
      case ProcessingStepStatus.inProgress:
        primaryColor = const Color(0xFFE8651A);
        bgColor = primaryColor.withValues(alpha: 0.15);
        statusIcon = Icons.pending;
        break;
      case ProcessingStepStatus.pending:
        primaryColor = Colors.grey;
        bgColor = Colors.grey.withValues(alpha: 0.1);
        statusIcon = Icons.radio_button_unchecked;
        break;
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Step indicator column with line
          SizedBox(
            width: 40,
            child: Column(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: bgColor,
                    shape: BoxShape.circle,
                  ),
                  child: step.status == ProcessingStepStatus.inProgress
                      ? _SpinningIcon(icon: step.icon, color: primaryColor)
                      : Icon(
                          step.status == ProcessingStepStatus.completed
                              ? Icons.check
                              : step.icon,
                          size: 16,
                          color: primaryColor,
                        ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: step.status == ProcessingStepStatus.completed
                          ? const Color(0xFF2D8F4E).withValues(alpha: 0.3)
                          : Colors.grey.withValues(alpha: 0.2),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Step content
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      step.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: step.status == ProcessingStepStatus.inProgress
                            ? FontWeight.w600
                            : FontWeight.normal,
                        color: step.status == ProcessingStepStatus.pending
                            ? Colors.grey[500]
                            : Colors.grey[800],
                      ),
                    ),
                  ),
                  Icon(
                    statusIcon,
                    size: 20,
                    color: primaryColor,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpinningIcon extends StatefulWidget {
  final IconData icon;
  final Color color;

  const _SpinningIcon({required this.icon, required this.color});

  @override
  State<_SpinningIcon> createState() => _SpinningIconState();
}

class _SpinningIconState extends State<_SpinningIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.rotate(
          angle: _controller.value * 2 * 3.14159,
          child: Icon(
            widget.icon,
            size: 16,
            color: widget.color,
          ),
        );
      },
    );
  }
}
