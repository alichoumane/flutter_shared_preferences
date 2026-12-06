import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  final String name;
  final String city;
  final bool darkMode;
  final void Function(String name, String city, bool dark) onSave;
  final void Function() onReset;

  const SettingsPage({
    super.key,
    required this.name,
    required this.city,
    required this.darkMode,
    required this.onSave,
    required this.onReset,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final TextEditingController nameController;
  late String city;
  late bool darkMode;

  final cities = ['Beirut', 'Paris', 'London', 'Dubai', 'New York'];

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.name);
    city = widget.city.isEmpty ? cities.first : widget.city;
    darkMode = widget.darkMode;
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Your name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          DropdownMenu<String>(
            initialSelection: city,
            label: const Text('City'),
            expandedInsets: EdgeInsets.zero, // full width
            dropdownMenuEntries: cities
                .map((c) => DropdownMenuEntry(value: c, label: c))
                .toList(),
            onSelected: (value) {
              if (value != null) {
                setState(() => city = value);
              }
            },
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            title: const Text('Dark mode'),
            value: darkMode,
            onChanged: (value) => setState(() => darkMode = value),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            child: const Text('Save'),
            onPressed: () {
              widget.onSave(nameController.text.trim(), city, darkMode);
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            child: const Text('Reset'),
            onPressed: () {
              widget.onReset();
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
