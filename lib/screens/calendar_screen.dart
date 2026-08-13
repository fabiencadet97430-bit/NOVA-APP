import "package:flutter/material.dart";
import "package:intl/intl.dart";
import "package:provider/provider.dart";

import "../models/weekly_plan.dart";
import "../providers/app_state.dart";

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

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
    final state = context.watch<AppState>();
    final start = state.weeklyPlan.weekStart;
    final end = start.add(const Duration(days: 6));
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
        children: [
          Text(
            "Your calendar",
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF2B173D),
                ),
          ),
          const SizedBox(height: 6),
          Text(
            "${DateFormat("MMM d").format(start)} – ${DateFormat("MMM d, yyyy").format(end)}",
            style: const TextStyle(color: Color(0xFF6E6074), fontSize: 15),
          ),
          const SizedBox(height: 24),
          Card(
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: state.weeklyPlan.days.map((day) {
                  final color = _colorFor(day.type);
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    child: Row(
                      children: [
                        SizedBox(width: 100, child: Text(day.day, style: const TextStyle(fontWeight: FontWeight.w700))),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: day.type == DayType.fast ? 0.35 : day.type == DayType.cheat ? 1 : 0.7,
                              minHeight: 9,
                              color: color,
                              backgroundColor: color.withOpacity(0.12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 55,
                          child: Text(day.type.label, textAlign: TextAlign.right, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            "Your rhythm is a guide, not a rule. Listen to your body and adjust as needed.",
            style: TextStyle(color: Color(0xFF766B7B), fontStyle: FontStyle.italic, height: 1.4),
          ),
        ],
      ),
    );
  }
}