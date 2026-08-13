import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../providers/app_state.dart";

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _weightController;
  late final TextEditingController _heightController;
  String _activityLevel = "Moderately active";

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    _nameController = TextEditingController(text: state.name);
    _weightController = TextEditingController(text: state.weightKg?.toString() ?? "");
    _heightController = TextEditingController(text: state.heightCm?.toString() ?? "");
    _activityLevel = state.activityLevel;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await context.read<AppState>().updateProfile(
          nextName: _nameController.text,
          nextWeightKg: double.tryParse(_weightController.text),
          nextHeightCm: double.tryParse(_heightController.text),
          nextActivityLevel: _activityLevel,
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Profile saved locally")),
    );
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
        children: [
          Text(
            "Your profile",
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF2B173D),
                ),
          ),
          const SizedBox(height: 6),
          const Text(
            "Nova uses these details to make her guidance more personal.",
            style: TextStyle(color: Color(0xFF6E6074), fontSize: 15),
          ),
          const SizedBox(height: 24),
          _FieldLabel("Name"),
          TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(hintText: "What should Nova call you?"),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FieldLabel("Weight"),
                    TextField(
                      controller: _weightController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(hintText: "e.g. 72", suffixText: "kg"),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FieldLabel("Height"),
                    TextField(
                      controller: _heightController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(hintText: "e.g. 175", suffixText: "cm"),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _FieldLabel("Activity level"),
          DropdownButtonFormField<String>(
            value: _activityLevel,
            decoration: const InputDecoration(),
            items: const [
              DropdownMenuItem(value: "Mostly sedentary", child: Text("Mostly sedentary")),
              DropdownMenuItem(value: "Lightly active", child: Text("Lightly active")),
              DropdownMenuItem(value: "Moderately active", child: Text("Moderately active")),
              DropdownMenuItem(value: "Very active", child: Text("Very active")),
            ],
            onChanged: (value) => setState(() => _activityLevel = value ?? _activityLevel),
          ),
          const SizedBox(height: 26),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check_rounded),
            label: const Text("Save profile"),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF3ECF8),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lock_outline_rounded, color: Color(0xFF6D4790)),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Your profile and weekly plan stay on this device. Nova only receives them when you ask for advice.",
                    style: TextStyle(color: Color(0xFF5C446A), height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF49354F))),
      );
}