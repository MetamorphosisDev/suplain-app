import 'package:flutter/material.dart';
import 'package:suplain_application/core/theme/app_style.dart';

class OnboardingProgress extends StatelessWidget {
  final int currentStep;

  const OnboardingProgress({super.key, required this.currentStep});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _stepItem(1, 'Business Profile'),
            Expanded(
              child: Container(
                height: 2,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                color: currentStep >= 2 ? AppStyle.primary : AppStyle.border,
              ),
            ),
            _stepItem(2, 'Business Information'),
          ],
        ),
      ],
    );
  }

  Widget _stepItem(int step, String label) {
    final isActive = currentStep >= step;

    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: isActive ? AppStyle.primary : AppStyle.border,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            '$step',
            style: TextStyle(
              color: isActive ? Colors.white : AppStyle.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
            color: isActive ? AppStyle.primary : AppStyle.textSecondary,
          ),
        ),
      ],
    );
  }
}
