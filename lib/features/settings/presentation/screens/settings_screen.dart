import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late TextEditingController _apiKeyController;
  bool _obscureKey = true;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsProvider);
    _apiKeyController = TextEditingController(text: settings.apiKey);
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  void _showPrivacyPolicy() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: const SingleChildScrollView(
          child: Text(
            'Your data safety is our priority. All resumes, personal details, contact lists, and profile images are saved locally on your device storage directory.\n\nAI queries are processed directly using Google Gemini API. We do not host intermediate servers or track your profile content. Please handle your Gemini API keys securely.',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showAbout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About AI Resume Architect'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Version: 1.0.0'),
            SizedBox(height: 8),
            Text('Powered by Google Gemini REST API and Flutter Material 3.'),
            SizedBox(height: 12),
            Text('Designed for creating high-impact resumes with pixel-perfect PDF layouts.'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
        title: const Text('App Settings'),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // API Key Card
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: theme.colorScheme.onSurface.withOpacity(0.08)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.key, color: theme.colorScheme.primary),
                        const SizedBox(width: 8),
                        const Text('Gemini API Integration', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                    const Divider(height: 24),
                    const Text(
                      'Provide your Google Gemini API Key. Keys are stored locally on your device and are never shared with external services.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _apiKeyController,
                            obscureText: _obscureKey,
                            decoration: InputDecoration(
                              labelText: 'Gemini API Key',
                              suffixIcon: IconButton(
                                icon: Icon(_obscureKey ? Icons.visibility_off : Icons.visibility),
                                onPressed: () {
                                  setState(() {
                                    _obscureKey = !_obscureKey;
                                  });
                                },
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton(
                        onPressed: () {
                          ref.read(settingsProvider.notifier).setApiKey(_apiKeyController.text.trim());
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Gemini API key saved!')),
                          );
                        },
                        child: const Text('Save Key'),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Preferences Card
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: theme.colorScheme.onSurface.withOpacity(0.08)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.brush_outlined, color: theme.colorScheme.primary),
                        const SizedBox(width: 8),
                        const Text('Appearance & Style', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                    const Divider(height: 24),

                    // Theme Selector
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Theme Mode'),
                      subtitle: Text(settings.themeMode.name.toUpperCase()),
                      trailing: DropdownButton<ThemeMode>(
                        value: settings.themeMode,
                        onChanged: (mode) {
                          if (mode != null) {
                            ref.read(settingsProvider.notifier).setThemeMode(mode);
                          }
                        },
                        items: ThemeMode.values
                            .map((m) => DropdownMenuItem(value: m, child: Text(m.name.toUpperCase())))
                            .toList(),
                      ),
                    ),
                    
                    const Divider(),

                    // Font Size Selector
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Default Resume Font Size'),
                            Text('${settings.fontSize.toInt()}pt', style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                        Slider(
                          min: 10,
                          max: 18,
                          divisions: 8,
                          value: settings.fontSize,
                          onChanged: (val) {
                            ref.read(settingsProvider.notifier).setFontSize(val);
                          },
                        ),
                      ],
                    ),

                    const Divider(),

                    // Default Template Selector
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Default PDF Template'),
                      trailing: DropdownButton<String>(
                        value: settings.defaultTemplate,
                        onChanged: (val) {
                          if (val != null) {
                            ref.read(settingsProvider.notifier).setDefaultTemplate(val);
                          }
                        },
                        items: [
                          'Modern', 'Professional', 'Minimal', 'Elegant', 'Corporate',
                          'Creative', 'Blue', 'Black', 'Executive', 'Developer'
                        ].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // About Card
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: theme.colorScheme.onSurface.withOpacity(0.08)),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: const Text('Privacy Policy'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _showPrivacyPolicy,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: const Text('About App'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _showAbout,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
