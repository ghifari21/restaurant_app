import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_app/providers/services/shared_preferences_provider.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Settings',
          style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
        ),
        leading: BackButton(color: Theme.of(context).colorScheme.onPrimary),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Dark Theme'),
            subtitle: const Text('Enable dark theme for the app'),
            trailing: Consumer<SharedPreferencesProvider>(
              builder: (context, provider, _) {
                return Switch.adaptive(
                  value: provider.isDarkMode,
                  onChanged: (value) {
                    provider.saveThemeSetting(value);
                  },
                );
              },
            ),
          ),

          const Divider(),

          ListTile(
            title: const Text('Daily Notification'),
            subtitle: const Text('Get reminder to eat lunch at 11 AM'),
            trailing: Consumer<SharedPreferencesProvider>(
              builder: (context, provider, _) {
                return Switch.adaptive(
                  value: provider.isReminderEnabled,
                  onChanged: (value) {
                    provider.saveReminderSetting(value);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
