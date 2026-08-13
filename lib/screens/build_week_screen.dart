import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../models/weekly_plan.dart";
import "../providers/app_state.dart";
import "nova_advice_screen.dart";

class BuildWeekScreen extends StatelessWidget {
  const BuildWeekScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
        children: [
          Text(
            "Build your week",
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF2B173D),
                ),
          ),
          const SizedBox(height: 6),
          Text(
            "A little structure, a lot more intention.",
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: const Color(0xFF6E6074),
                ),
          ),
          const SizedBox(height: 24),
          _SectionLabel(label: "Your focus"),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: WellnessGoal.values.map((goal) {
              final selected = state.goal == goal;
              return ChoiceChip(
                label: Text(goal.label),
                selected: selected,
                onSelected: (_) => state.setGoal(goal),
                selectedColor: const Color(0xFFE4D4F4),
                labelStyle: TextStyle(
                  color: selected ? const Color(0xFF54217A) : const Color(0xFF5E5365),
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
                side: BorderSide(
                  color: selected ? const Color(0xFF8F5DB7) : const Color(0xFFE5DDE8),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 26),
          _SectionLabel(label: "Tap a day to choose its rhythm"),
          const SizedBox(height: 12),
          ...state.weeklyPlan.days.asMap().entries.map(
                (entry) => _DayCard(
                  dayPlan: entry.value,
                  onTypeSelected: (type) => state.setDayType(entry.key, type),
                ),
              ),
          const SizedBox(height: 14),
          _Legend(),
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: state.isAdviceLoading
                ? null
                : () async {
                    await state.getAdvice();
                    if (context.mounted) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const NovaAdviceScreen(),
                        ),
                      );
                    }
                  },
            icon: state.isAdviceLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.auto_awesome_rounded),
            label: Text(state.isAdviceLoading ? "Nova is thinking..." : "Get Nova's advice"),
          ),
          const SizedBox(height: 20),
          const DisclaimerCard(),
        ],
      ),
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({required this.dayPlan, required this.onTypeSelected});

  final DayPlan dayPlan;
  final ValueChanged<DayType> onTypeSelected;

  Color _colorFor(DayType type) {
    switch (type) {
      case DayType.fast:
        return const Color(0xFF7452A6);
      case DayType.normal:
        return const Color(0xFF4C966B);
      case DayType.cheat:
        return const Color(0xFFC8952E);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = _colorFor(dayPlan.type);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: accent.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.calendar_today_rounded, size: 18, color: accent),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    dayPlan.day,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ),
                Text(
                  dayPlan.type.label,
                  style: TextStyle(color: accent, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: DayType.values.map((type) {
                final selected = dayPlan.type == type;
                final typeColor = _colorFor(type);
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: type == DayType.cheat ? 0 : 7),
                    child: OutlinedButton(
                      onPressed: () => onTypeSelected(type),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: selected ? Colors.white : typeColor,
                        backgroundColor: selected ? typeColor : Colors.transparent,
                        side: BorderSide(color: selected ? typeColor : typeColor.withOpacity(0.35)),
                        padding: const EdgeInsets.symmetric(vertical: 9),
                      ),
                      child: Text(type.label),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Text(
        label.toUpperCase(),
        style: const TextStyle(
          color: Color(0xFF907A9A),
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
        ),
      );
}

class _Legend extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: DayType.values.map((type) {
          final colors = {
            DayType.fast: const Color(0xFF7452A6),
            DayType.normal: const Color(0xFF4C966B),
            DayType.cheat: const Color(0xFFC8952E),
          };
          return Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                CircleAvatar(radius: 4, backgroundColor: colors[type]),
                const SizedBox(width: 5),
                Text(type.label, style: const TextStyle(color: Color(0xFF766B7B))),
              ],
            ),
          );
        }).toList(),
      );
}

class DisclaimerCard extends StatelessWidget {
  const DisclaimerCard({super.key});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF7EA),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF2D6A2)),
        ),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline_rounded, color: Color(0xFFAD7620), size: 20),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                "Always consult your doctor before starting any diet or fasting plan. This is not medical advice.",
                style: TextStyle(color: Color(0xFF795D30), height: 1.35, fontSize: 12),
              ),
            ),
          ],
        ),
      );
}