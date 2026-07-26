import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Settings (Parent PRD §4.4): children read-only, language, logout.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(children: [
        const ListTile(
          leading: Icon(Icons.family_restroom),
          title: Text('الأبناء'),
          subtitle: Text('يُدار الربط من قبل المدرسة'),
        ),
        const ListTile(
          leading: Icon(Icons.language),
          title: Text('اللغة'),
          subtitle: Text('العربية'), // en toggle: build slice (l10n .arb files)
        ),
        ListTile(
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text('تسجيل الخروج'),
          onTap: () async {
            await Supabase.instance.client.auth.signOut();
            if (context.mounted) Navigator.of(context).pop();
          },
        ),
      ]),
    );
  }
}
