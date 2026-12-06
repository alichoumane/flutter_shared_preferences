import 'package:flutter/material.dart';
import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';

import 'settings_page.dart';

// One shared instance for the whole app.
final store = EncryptedSharedPreferences();

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // User choices (loaded from storage at startup)
  String name = '';
  String city = '';
  bool darkMode = false;

  @override
  void initState() {
    super.initState();
    loadSettings();
  }

  // READ: getString returns '' when nothing is saved
  void loadSettings() async {
    String savedName = await store.getString('name');
    String savedCity = await store.getString('city');
    String savedTheme = await store.getString('theme');
    setState(() {
      name = savedName;
      city = savedCity;
      darkMode = savedTheme == 'dark';
    });
  }

  // SAVE: the library only stores strings
  void saveSettings(String newName, String newCity, bool newDark) async {
    await store.setString('name', newName);
    await store.setString('city', newCity);
    await store.setString('theme', newDark ? 'dark' : 'light');
    setState(() {
      name = newName;
      city = newCity;
      darkMode = newDark;
    });
  }

  // DELETE: wipe everything at once.
  // (Calling store.remove() on several keys in a row crashes because of a
  // bug in encrypted_shared_preferences 3.0.1.)
  void resetSettings() async {
    await store.clear();
    setState(() {
      name = '';
      city = '';
      darkMode = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
      home: HomePage(
        name: name,
        city: city,
        darkMode: darkMode,
        onSave: saveSettings,
        onReset: resetSettings,
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  final String name;
  final String city;
  final bool darkMode;
  final void Function(String name, String city, bool dark) onSave;
  final void Function() onReset;

  const HomePage({
    super.key,
    required this.name,
    required this.city,
    required this.darkMode,
    required this.onSave,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My App'),
        backgroundColor: Colors.blueAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SettingsPage(
                    name: name,
                    city: city,
                    darkMode: darkMode,
                    onSave: onSave,
                    onReset: onReset,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              name.isEmpty ? 'Hello!' : 'Hello, $name!',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(city.isEmpty ? 'No city saved yet' : 'City: $city'),
            const SizedBox(height: 24),
            const Text('Tap ⚙️ to change your settings'),
          ],
        ),
      ),
    );
  }
}
