import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/settings/settings_cubit.dart';
import '../../core/theme/app_colors.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Settings', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, settings) {
          final cubit = context.read<SettingsCubit>();
          return ListView(
            children: [
              _Section('Appearance'),
              ..._themeOptions(settings.themeMode, cubit.setThemeMode),
              const Divider(height: 1, indent: 16, endIndent: 16),
              _Section('Language'),
              ..._langOptions(settings.language, cubit.setLanguage),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _themeOptions(
      ThemeMode current, void Function(ThemeMode) onChanged) {
    final options = [
      (ThemeMode.system, Icons.brightness_auto_rounded, 'System default'),
      (ThemeMode.light, Icons.light_mode_rounded, 'Light'),
      (ThemeMode.dark, Icons.dark_mode_rounded, 'Dark'),
    ];
    return options.map((opt) {
      final (mode, icon, label) = opt;
      return ListTile(
        leading: Icon(icon,
            color: current == mode ? AppColors.primary : AppColors.slate),
        title: Text(label),
        trailing: current == mode
            ? const Icon(Icons.check_rounded, color: AppColors.primary)
            : null,
        onTap: () => onChanged(mode),
      );
    }).toList();
  }

  static const _langs = [
    ('en', 'English'),
    ('hi', 'हिंदी — Hindi'),
    ('ta', 'தமிழ் — Tamil'),
    ('te', 'తెలుగు — Telugu'),
  ];

  List<Widget> _langOptions(
      String current, void Function(String) onChanged) {
    return _langs.map((pair) {
      final (code, name) = pair;
      return ListTile(
        title: Text(name),
        trailing: current == code
            ? const Icon(Icons.check_rounded, color: AppColors.primary)
            : null,
        onTap: () => onChanged(code),
      );
    }).toList();
  }
}

class _Section extends StatelessWidget {
  final String title;
  const _Section(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.slate,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}
