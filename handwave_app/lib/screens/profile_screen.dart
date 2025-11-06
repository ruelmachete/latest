import 'dart:io'; // Keep only one of these
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // Keep only one of these
import 'package:permission_handler/permission_handler.dart'; // Ensure this is at the top
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// A simple data model for history items
class HistoryItem {
  final String phrase;
  final String time;
  HistoryItem({required this.phrase, required this.time});
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  File? _profileImage;
  final ImagePicker _picker = ImagePicker();

  String _userName = 'Ruel Machete';

  // State variables to hold dynamic data
  final List<String> _savedPhrases = [
    'I need help',
    'Where\'s the bathroom?',
  ];

  final List<HistoryItem> _recentHistory = [
    HistoryItem(time: 'Today, 2:30 PM', phrase: 'Thank you very much'),
    HistoryItem(time: 'Today, 1:15 PM', phrase: 'Can you help me?'),
  ];

  // --- Permission and Image Picking logic (Unchanged) ---
  Future<bool> _requestPermission(Permission permission) async {
    if (await permission.isGranted) {
      return true;
    } else {
      final result = await permission.request();
      return result.isGranted;
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    Permission requiredPermission =
        source == ImageSource.camera ? Permission.camera : Permission.photos;

    final hasPermission = await _requestPermission(requiredPermission);
    if (!hasPermission && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Permission for ${source == ImageSource.camera ? 'camera' : 'gallery'} was denied.'),
          action: SnackBarAction(
            label: 'Settings',
            onPressed: () {
              Navigator.pushNamed(context, '/settings');
            },
          ),
        ),
      );
      return;
    }

    try {
      final pickedFile =
          await _picker.pickImage(source: source, imageQuality: 75);
      if (pickedFile != null) {
        setState(() {
          _profileImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to pick image.')),
        );
      }
    }
  }

  Future<void> _showImageSourceSelector() async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take a Photo'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditNameDialog() async {
    final nameController = TextEditingController(text: _userName);

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Edit Name'),
          content: TextFormField(
            controller: nameController,
            autofocus: true,
            decoration: const InputDecoration(hintText: "Enter your name"),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('Save'),
              onPressed: () async {
                final newName = nameController.text.trim();
                if (newName.isNotEmpty) {
                  await _updateUserName(
                      newName); // ✅ Wait for API & prefs update
                  if (mounted) {
                    Navigator.of(context).pop(); // Close only after update
                  }
                }
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _showAddPhraseDialog() async {
    final phraseController = TextEditingController();
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Add Saved Phrase'),
          content: TextFormField(
            controller: phraseController,
            autofocus: true,
            decoration: const InputDecoration(hintText: "Enter phrase..."),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('Save'),
              onPressed: () {
                if (phraseController.text.isNotEmpty) {
                  setState(() {
                    _savedPhrases.add(phraseController.text);
                  });
                }
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  // --- NEW: A function to show the Edit Phrase dialog ---
  Future<void> _showEditPhraseDialog(int index, String oldPhrase) async {
    final phraseController = TextEditingController(text: oldPhrase);
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Edit Phrase'),
          content: TextFormField(
            controller: phraseController,
            autofocus: true,
            decoration: const InputDecoration(hintText: "Enter phrase..."),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('Save'),
              onPressed: () {
                if (phraseController.text.isNotEmpty) {
                  setState(() {
                    _savedPhrases[index] = phraseController.text;
                  });
                }
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  // --- MODIFIED: Renamed to clearly be for one phrase ---
  void _deletePhrase(String phraseToDelete) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Phrase'),
          content: Text('Are you sure you want to delete "$phraseToDelete"?'),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('Delete'),
              onPressed: () {
                setState(() {
                  _savedPhrases.remove(phraseToDelete);
                });
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  // --- NEW: A bottom sheet to show options for a saved phrase ---
  void _showPhraseOptions(int index, String phrase) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Edit'),
              onTap: () {
                Navigator.pop(context); // Close the bottom sheet
                _showEditPhraseDialog(index, phrase); // Open the edit dialog
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('Remove', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context); // Close the bottom sheet
                _deletePhrase(phrase); // Open the delete confirmation dialog
              },
            ),
          ],
        ),
      ),
    );
  }

  void _clearHistory() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Clear History'),
          content:
              const Text('Are you sure you want to clear all recent history?'),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('Clear All'),
              onPressed: () {
                setState(() {
                  _recentHistory.clear();
                });
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _logout() async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to log out?'),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('Logout'),
              onPressed: () async {
                // Clear saved login info
                final prefs = await SharedPreferences.getInstance();
                await prefs.clear();

                if (!mounted) return;

                Navigator.of(context).pop(); // Close dialog
                Navigator.of(context).pushReplacementNamed('/login');
              },
            ),
          ],
        );
      },
    );
  }

  // Fetch user data from API
  Future<void> _fetchUserData() async {
    final response = await http.get(
      Uri.parse("http://192.168.0.106/handwave_api/get_user.php?id=1"),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data["success"] == true && mounted) {
        setState(() {
          _userName = data["data"]["name"];
        });

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("userName", data["data"]["name"]);
      }
    }
  }

// Update user name in API
  Future<void> _updateUserName(String newName) async {
    try {
      // 1. Call your backend API to update database
      final response = await http.post(
        Uri.parse("http://192.168.0.106/handwave_api/update_name.php"),
        body: {
          "id": "1", // Make sure this is the correct user ID
          "name": newName,
        },
      );

      final data = json.decode(response.body);

      if (data["success"] == true) {
        // 2. Save to SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("userName", newName);

        // 3. Update UI
        setState(() {
          _userName = newName;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Username updated successfully!')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Update failed: ${data['message']}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating username: $e')),
      );
    }
  }

  Future<void> _loadUserNameFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final savedName = prefs.getString("userName");
    if (savedName != null && mounted) {
      setState(() {
        _userName = savedName;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _loadUserNameFromPrefs(); // Load saved username immediately
    _fetchUserData(); // Update from server
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Profile'),
        actions: [
          Tooltip(
            message: 'Settings',
            child: IconButton(
              icon: Icon(Icons.settings_outlined, color: theme.primaryColor),
              onPressed: () {
                Navigator.pushNamed(context,
                    '/settings'); // Uncomment if you have a '/settings' route
              },
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
        children: [
          _buildProfileHeader(context),
          const SizedBox(height: 32),
          _buildSection(
            context,
            title: 'Saved Phrases',
            action: TextButton(
              onPressed: _showAddPhraseDialog,
              child: Text('Add', style: TextStyle(color: theme.primaryColor)),
            ),
            child: _buildSavedPhrases(context),
          ),
          const SizedBox(height: 32),
          _buildSection(
            context,
            title: 'Recent History',
            action: TextButton(
              onPressed: _recentHistory.isNotEmpty ? _clearHistory : null,
              child: Text('Clear All',
                  style: TextStyle(
                      color: _recentHistory.isNotEmpty
                          ? theme.primaryColor
                          : Colors.grey)),
            ),
            child: _buildRecentHistory(context),
          ),
          const SizedBox(height: 32),
          // Logout Button
          ElevatedButton(
            onPressed: _logout,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red, // Or theme.colorScheme.error
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Logout',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: _showImageSourceSelector,
          child: Stack(
            alignment: Alignment.bottomRight,
            children: [
              CircleAvatar(
                radius: 50,
                backgroundImage: _profileImage != null
                    ? FileImage(_profileImage!)
                    : const AssetImage('assets/images/profile_pic.jpg')
                        as ImageProvider,
                backgroundColor: Colors.grey[200],
              ),
              CircleAvatar(
                radius: 16,
                backgroundColor: Theme.of(context).primaryColor,
                child:
                    const Icon(Icons.camera_alt, color: Colors.white, size: 18),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _userName,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _showEditNameDialog,
              child: Icon(Icons.edit,
                  color: Theme.of(context).primaryColor, size: 20),
            ),
          ],
        )
      ],
    );
  }

  Widget _buildSection(BuildContext context,
      {required String title, Widget? action, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            if (action != null) action,
          ],
        ),
        const SizedBox(height: 16),
        child,
      ],
    );
  }

  Widget _buildSavedPhrases(BuildContext context) {
    return Card(
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: _savedPhrases.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(24.0),
              child: Center(
                  child: Text('No saved phrases yet.',
                      style: TextStyle(color: Colors.grey))),
            )
          : Column(
              children: _savedPhrases.asMap().entries.map((entry) {
                int index = entry.key;
                String phrase = entry.value;
                return Column(
                  children: [
                    _buildPhraseTile(context, phrase,
                        () => _showPhraseOptions(index, phrase)),
                    if (index < _savedPhrases.length - 1)
                      const Divider(height: 1, indent: 16, endIndent: 16),
                  ],
                );
              }).toList(),
            ),
    );
  }

  Widget _buildRecentHistory(BuildContext context) {
    return Card(
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: _recentHistory.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(24.0),
              child: Center(
                  child: Text('Your history is empty.',
                      style: TextStyle(color: Colors.grey))),
            )
          : Column(
              children: _recentHistory.asMap().entries.map((entry) {
                int index = entry.key;
                HistoryItem item = entry.value;
                return Column(
                  children: [
                    _buildHistoryTile(context,
                        time: item.time, phrase: item.phrase),
                    if (index < _recentHistory.length - 1)
                      const Divider(height: 1, indent: 16, endIndent: 16),
                  ],
                );
              }).toList(),
            ),
    );
  }

  // --- MODIFIED: Now uses a more_horiz icon and a generic callback ---
  Widget _buildPhraseTile(
      BuildContext context, String phrase, VoidCallback onMoreTap) {
    return ListTile(
      title: Text(phrase, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: IconButton(
        icon: const Icon(Icons.more_horiz, color: Colors.grey),
        onPressed: onMoreTap,
      ),
    );
  }

  ListTile _buildHistoryTile(BuildContext context,
      {required String time, required String phrase}) {
    return ListTile(
      title: Text(phrase, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(time, style: TextStyle(color: Colors.grey[600])),
    );
  }
}
