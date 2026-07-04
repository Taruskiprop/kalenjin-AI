import 'package:flutter/material.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('How to Use'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.deepPurple, Colors.purpleAccent],
            ),
          ),
        ),
        backgroundColor: Colors.transparent,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF3E5F5), Color(0xFFE8EAF6)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildSection(
              context,
              'Login',
              'First time? Use these credentials:',
              [
                'Email: kipropboniface@gmail.com',
                'Password: 1234',
              ],
              Icons.login,
            ),
            _buildSection(
              context,
              'Translation',
              'Translate English to Kalenjin:',
              [
                '1. Type English text in the chat input',
                '2. Make sure Translate mode is selected',
                '3. Tap send - see Kalenjin translation',
              ],
              Icons.translate,
            ),
            _buildSection(
              context,
              'Boys Names',
              'Find meaning of Kalenjin names:',
              [
                '1. Select Name mode',
                '2. Type a name (Kiprop, Kiprono, Chebet)',
                '3. Get the cultural meaning',
              ],
              Icons.boy,
            ),
            _buildSection(
              context,
              'Clans',
              'Learn about Kalenjin clans:',
              [
                '1. Select Clan mode',
                '2. Type clan name or totem',
                '3. View totem and meaning',
              ],
              Icons.groups,
            ),
            _buildSection(
              context,
              'Tips',
              'Quick actions:',
              [
                '📋 Copy icon: Copy translation to clipboard',
                '🔊 Speak icon: Listen to Kalenjin pronunciation',
                '♡ Favorite icon: Save to favorites',
                '🧹 Clear icon: Reset conversation',
                '⋯ Menu: Access History & Settings',
                '⚙️ Settings: Change server URL',
                '🌙 Dark Mode: Toggle in menu',
              ],
              Icons.lightbulb,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    String subtitle,
    List<String> items,
    IconData icon,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.deepPurple),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(subtitle, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 12),
            ...items.map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text('• $item'),
                )),
          ],
        ),
      ),
    );
  }
}