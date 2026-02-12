
import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Settings', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _buildSetting('Notifications', true),
            _buildSetting('Sound', true),
            _buildSetting('Dark Mode', false),
            
            const Divider(),
            
            ListTile(
              title: const Text('Language', style: TextStyle(fontWeight: FontWeight.bold)),
              trailing: const Text('English (US)'),
              onTap: () {},
            ),
            
            ListTile(
              title: const Text('App Version', style: TextStyle(fontWeight: FontWeight.bold)),
              trailing: const Text('v1.0.0'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSetting(String title, bool value) {
    return SwitchListTile(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      value: value,
      onChanged: (val) {},
      activeColor: AppColors.primary,
    );
  }
}
