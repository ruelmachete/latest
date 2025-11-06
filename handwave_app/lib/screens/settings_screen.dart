import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme_manager.dart';
import '../widgets/display_manager.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _selectedLanguage = 'FSL';
  double _recognitionSpeed = 0.5;
  bool _isOfflineMode = false;

  // Controllers for the password fields
  final TextEditingController _currentPasswordController =
      TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmNewPasswordController =
      TextEditingController();

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmNewPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeManager = Provider.of<ThemeManager>(context);
    final displayManager = Provider.of<DisplayManager>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        children: [
          _buildSectionHeader('Account'),
          ListTile(
            title: Text('Change Password',
                style: Theme.of(context).textTheme.titleMedium),
            leading: const Icon(Icons.lock),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: _showChangePasswordDialog,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          ),
          const Divider(height: 32),
          _buildSectionHeader('Language'),
          _buildLanguageOption('Filipino Sign Language (FSL)', 'FSL'),
          _buildLanguageOption('American Sign Language (ASL)', 'ASL'),
          const Divider(height: 32),
          _buildSectionHeader('Display Preferences'),
          _buildSliderTile(
            title: 'Text Size',
            value: displayManager.sliderValue,
            onChanged: (value) {
              displayManager.updateTextScale(value);
            },
            minLabel: 'A',
            maxLabel: 'A',
            isFontSize: true,
          ),
          _buildSliderTile(
            title: 'Contrast',
            value: displayManager.contrastLevel == AppContrast.high ? 1.0 : 0.0,
            onChanged: (value) {
              final newLevel =
                  value > 0.5 ? AppContrast.high : AppContrast.normal;
              displayManager.updateContrast(newLevel);
            },
            minLabel: 'Low',
            maxLabel: 'High',
            divisions:
                1, // This correctly makes the slider snap between 0.0 and 1.0
          ),
          SwitchListTile(
            title: Text('Dark Mode',
                style: Theme.of(context).textTheme.titleMedium),
            value: themeManager.themeMode == ThemeMode.dark,
            onChanged: (value) {
              themeManager.toggleTheme(value);
            },
            secondary: const Icon(Icons.nightlight_round),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          ),
          const Divider(height: 32),
          _buildSectionHeader('Offline Mode'),
          SwitchListTile(
            title: Text('Enable local AI processing',
                style: Theme.of(context).textTheme.titleMedium),
            value: _isOfflineMode,
            onChanged: (value) => setState(() => _isOfflineMode = value),
            secondary: const Icon(Icons.airplanemode_active),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          ),
          const Divider(height: 32),
          _buildSectionHeader('Gesture Sensitivity'),
          _buildSliderTile(
            title: 'Recognition Speed',
            subtitle: 'Adjust detection threshold for gesture recognition',
            value: _recognitionSpeed,
            onChanged: (value) => setState(() => _recognitionSpeed = value),
            minLabel: 'Slow',
            maxLabel: 'Fast',
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge,
      ),
    );
  }

  Widget _buildLanguageOption(String title, String value) {
    return RadioListTile<String>(
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      value: value,
      groupValue: _selectedLanguage,
      onChanged: (newValue) {
        if (newValue != null) {
          setState(() {
            _selectedLanguage = newValue;
          });
        }
      },
      controlAffinity: ListTileControlAffinity.trailing,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
    );
  }

  Widget _buildSliderTile({
    required String title,
    String? subtitle,
    required double value,
    required ValueChanged<double> onChanged,
    String? minLabel,
    String? maxLabel,
    bool isFontSize = false,
    int? divisions,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        if (subtitle != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
          ),
        Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Text(minLabel ?? '',
                  style: isFontSize
                      ? Theme.of(context).textTheme.bodySmall
                      : Theme.of(context).textTheme.bodyMedium),
            ),
            Expanded(
              child: Slider(
                value: value,
                onChanged: onChanged,
                divisions: divisions,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(maxLabel ?? '',
                  style: isFontSize
                      ? Theme.of(context).textTheme.bodyLarge
                      : Theme.of(context).textTheme.bodyMedium),
            ),
          ],
        ),
      ],
    );
  }

  void _showChangePasswordDialog() {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Change Password'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _currentPasswordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Current Password',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _newPasswordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'New Password',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _confirmNewPasswordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Confirm New Password',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _clearPasswordFields();
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                _handleChangePassword(dialogContext);
              },
              child: const Text('Change Password'),
            ),
          ],
        );
      },
    );
  }

  void _handleChangePassword(BuildContext dialogContext) {
    final String currentPassword = _currentPasswordController.text;
    final String newPassword = _newPasswordController.text;
    final String confirmNewPassword = _confirmNewPasswordController.text;

    // Basic validation
    if (currentPassword.isEmpty ||
        newPassword.isEmpty ||
        confirmNewPassword.isEmpty) {
      _showSnackBar('Please fill all fields.');
      return;
    }

    if (newPassword != confirmNewPassword) {
      _showSnackBar('New passwords do not match.');
      return;
    }

    if (newPassword.length < 6) {
      _showSnackBar('New password must be at least 6 characters long.');
      return;
    }

    // In a real application, you would send these to an authentication service
    // For this example, we'll just simulate success.
    print('Current Password: $currentPassword');
    print('New Password: $newPassword');

    Navigator.of(dialogContext).pop(); // Close the dialog
    _showSnackBar('Password changed successfully!');
    _clearPasswordFields();
  }

  void _clearPasswordFields() {
    _currentPasswordController.clear();
    _newPasswordController.clear();
    _confirmNewPasswordController.clear();
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
