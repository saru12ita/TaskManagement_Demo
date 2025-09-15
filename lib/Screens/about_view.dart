import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({Key? key}) : super(key: key);

  void _openGithub() async {
    final Uri url = Uri.parse("https://github.com/yourusername/todo_app");
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("About")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const CircleAvatar(radius: 50, backgroundImage: AssetImage("assets/app_icon.png")),
            const SizedBox(height: 16),
            Text("Offline Todo App", style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text("Version 1.0.0", style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey)),
            const Divider(height: 40),
            const Text(
              "This is a fully offline Todo app powered by Hive database. Your data stays safe on your device with no cloud dependency.",
              textAlign: TextAlign.center,
            ),
            const Spacer(),
            ElevatedButton.icon(
              icon: const Icon(Icons.star),
              label: const Text("Rate Us"),
              onPressed: () {},
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.code),
              label: const Text("View on GitHub"),
              onPressed: _openGithub,
            ),
          ],
        ),
      ),
    );
  }
}
