import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          _buildSection(context, 'Preferences', [
            _buildToggle('Adaptive Timer', true),
            _buildToggle('Real-time Overlay', true),
            _buildToggle('Focus Notifications', false),
          ]),
          _buildSection(context, 'AI Configuration', [
             _buildSlider('Sensitivity', 0.7),
             _buildListTile('Face Mesh Mode', 'High Resolution'),
          ]),
          _buildSection(context, 'Account', [
             _buildListTile('Privacy Policy', 'Review how we process data'),
             _buildListTile('Logout', '', isDestructive: true),
          ]),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(title, style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold)),
        ),
        ...children,
        const Divider(),
      ],
    );
  }

  Widget _buildToggle(String title, bool value) {
    return SwitchListTile(
      title: Text(title),
      value: value,
      onChanged: (v) {},
    );
  }

  Widget _buildSlider(String title, double value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(title: Text(title), trailing: Text('${(value * 100).toInt()}%')),
        Slider(value: value, onChanged: (v) {}),
      ],
    );
  }

  Widget _buildListTile(String title, String subtitle, {bool isDestructive = false}) {
    return ListTile(
      title: Text(title, style: TextStyle(color: isDestructive ? Colors.red : null)),
      subtitle: subtitle.isNotEmpty ? Text(subtitle) : null,
      trailing: const Icon(Icons.chevron_right),
      onTap: () {},
    );
  }
}
