import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../providers/app_state.dart";
import "build_week_screen.dart";

class NovaAdviceScreen extends StatelessWidget {
  const NovaAdviceScreen({super.key});

  List<String> _sections(String text) {
    final chunks = text
        .split(RegExp(r"\n(?=#{1,3}\s)|\n\n"))
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();
    return chunks.isEmpty ? [text] : chunks;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final advice = state.advice;

    return Scaffold(
      appBar: AppBar(title: const Text("Nova's advice")),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF4E2370), Color(0xFF7950A2)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Row(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: Color(0x33FFFFFF),
                    child: Icon(Icons.auto_awesome_rounded, color: Colors.white),
                  ),
                  SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      "A thoughtful nudge for the week ahead.",
                      style: TextStyle(color: Colors.white, fontSize: 18, height: 1.25, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (state.isAdviceLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (state.adviceError != null)
              _ErrorCard(message: state.adviceError!, onRetry: state.getAdvice)
            else if (advice != null && advice.isNotEmpty)
              ..._sections(advice).asMap().entries.map(
                    (entry) => _AdviceCard(index: entry.key, content: entry.value),
                  )
            else
              const _AdviceCard(
                index: 0,
                content: "Build your week first, then ask Nova for a personalized starting point.",
              ),
            const SizedBox(height: 12),
            const DisclaimerCard(),
          ],
        ),
      ),
    );
  }
}

class _AdviceCard extends StatelessWidget {
  const _AdviceCard({required this.index, required this.content});
  final int index;
  final String content;

  @override
  Widget build(BuildContext context) {
    final colors = [
      const Color(0xFFF3ECF8),
      const Color(0xFFEEF7F0),
      const Color(0xFFFFF7EA),
    ];
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: colors[index % colors.length],
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Text(content, style: const TextStyle(fontSize: 15, height: 1.55, color: Color(0xFF3C3043))),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Card(
        color: const Color(0xFFFFF3F1),
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Nova needs a moment", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
              const SizedBox(height: 8),
              Text(message, style: const TextStyle(color: Color(0xFF734E4A), height: 1.4)),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text("Try again"),
              ),
            ],
          ),
        ),
      );
}