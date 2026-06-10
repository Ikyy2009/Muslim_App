import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/data_providers.dart';
import '../constants.dart';

class TasbihScreen extends StatelessWidget {
  const TasbihScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tasbihProvider = Provider.of<TasbihProvider>(context);
    final progress = tasbihProvider.count / tasbihProvider.target;
    final isComplete = tasbihProvider.count >= tasbihProvider.target;

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          // Header row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Target',
                      style: TextStyle(fontSize: 13, color: AppColors.greyText)),
                  DropdownButton<int>(
                    value: tasbihProvider.target,
                    underline: const SizedBox(),
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryGreen),
                    items: [33, 99, 100].map((int value) {
                      return DropdownMenuItem<int>(
                        value: value,
                        child: Text('$value x'),
                      );
                    }).toList(),
                    onChanged: (int? newValue) {
                      if (newValue != null) tasbihProvider.setTarget(newValue);
                    },
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('Total Hari Ini',
                      style: TextStyle(fontSize: 13, color: AppColors.greyText)),
                  Text(
                    '${tasbihProvider.totalToday}',
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryGreen),
                  ),
                ],
              ),
            ],
          ),

          // Progress bar
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: Colors.grey.withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation<Color>(
                  isComplete ? AppColors.accentGold : AppColors.primaryGreen),
            ),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '${tasbihProvider.count} / ${tasbihProvider.target}',
              style: const TextStyle(fontSize: 12, color: AppColors.greyText),
            ),
          ),

          const Spacer(),

          // Complete message
          if (isComplete)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.accentGold.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.accentGold),
              ),
              child: const Text(
                '🎉 MasyaAllah! Target tercapai!',
                style: TextStyle(
                    color: AppColors.accentGold,
                    fontWeight: FontWeight.bold,
                    fontSize: 14),
              ),
            ),

          const SizedBox(height: 20),

          // Tasbih circle button
          GestureDetector(
            onTap: () {
              HapticFeedback.mediumImpact();
              tasbihProvider.increment();
              // Extra haptic on target
              if (tasbihProvider.count == tasbihProvider.target) {
                HapticFeedback.heavyImpact();
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 100),
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isComplete ? AppColors.accentGold : AppColors.primaryGreen,
                boxShadow: [
                  BoxShadow(
                    color: (isComplete ? AppColors.accentGold : AppColors.primaryGreen)
                        .withValues(alpha: 0.35),
                    blurRadius: 30,
                    spreadRadius: 8,
                  ),
                ],
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${tasbihProvider.count}',
                      style: const TextStyle(
                        fontSize: 72,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Container(
                      width: 80,
                      height: 2,
                      color: Colors.white38,
                      margin: const EdgeInsets.symmetric(vertical: 6),
                    ),
                    Text(
                      '${tasbihProvider.target}',
                      style: const TextStyle(fontSize: 22, color: Colors.white60),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),
          const Text(
            'Ketuk lingkaran untuk menghitung',
            style: TextStyle(color: AppColors.greyText, fontSize: 13),
          ),

          const Spacer(),

          // Preset buttons + Reset
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final preset in [33, 99, 100])
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: OutlinedButton(
                    onPressed: () => tasbihProvider.setTarget(preset),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: tasbihProvider.target == preset
                            ? AppColors.primaryGreen
                            : Colors.grey.shade400,
                      ),
                      foregroundColor: tasbihProvider.target == preset
                          ? AppColors.primaryGreen
                          : AppColors.greyText,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                    ),
                    child: Text('$preset',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.refresh, size: 26, color: AppColors.greyText),
                tooltip: 'Reset',
                onPressed: () {
                  HapticFeedback.lightImpact();
                  tasbihProvider.reset();
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
