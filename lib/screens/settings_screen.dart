import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 10),

          const Center(
            child: Icon(
              Icons.settings,
              size: 90,
              color: Colors.teal,
            ),
          ),

          const SizedBox(height: 25),

          Card(
            elevation: 5,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: SwitchListTile(
              secondary: Icon(
                themeProvider.isDarkMode
                    ? Icons.dark_mode
                    : Icons.light_mode,
                color: Colors.teal,
              ),
              title: const Text(
                "Dark Mode",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                themeProvider.isDarkMode
                    ? "Dark Theme Enabled"
                    : "Light Theme Enabled",
              ),
              value: themeProvider.isDarkMode,
              activeColor: Colors.teal,
              onChanged: (value) {
                themeProvider.toggleTheme(value);
              },
            ),
          ),

          const SizedBox(height: 20),

          Card(
            elevation: 5,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: const ListTile(
              leading: Icon(
                Icons.info,
                color: Colors.teal,
              ),
              title: Text("Application"),
              subtitle: Text("BillEase v1.0.0"),
            ),
          ),

          const SizedBox(height: 20),

          Card(
            elevation: 5,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: const ListTile(
              leading: Icon(
                Icons.code,
                color: Colors.teal,
              ),
              title: Text("Developed With"),
              subtitle: Text("Flutter • Hive • Provider"),
            ),
          ),
        ],
      ),
    );
  }
}