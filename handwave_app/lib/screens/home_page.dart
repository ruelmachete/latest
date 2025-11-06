import 'package:flutter/material.dart';

// =======================================================
// MAIN WIDGET CLASS
// =======================================================
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildKeyFeaturesSection(),
            _buildHowItWorksSection(),
            _buildUserStoriesSection(),
            // NEW LOGIN BUTTON SECTION ADDED HERE
            _buildGetStartedSection(context),
            const SizedBox(height: 20), // Adjusted bottom spacing
          ],
        ),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: Colors.white,
      elevation: 0,
      title: Row(
        children: [
          Image.asset('assets/images/logo2.png', height: 24),
          const SizedBox(width: 8),
          const Text(
            'HandWave',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            // This line requires that you have a '/main' route defined in your main.dart
            Navigator.pushReplacementNamed(context, '/main');
            print("gumana");
          },
          child: const Text(
            'skip',
            style: TextStyle(
              color: Colors.blue,
              fontSize: 16,
            ),
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildKeyFeaturesSection() {
    return Container(
      padding: const EdgeInsets.all(24.0),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Key Features',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          SizedBox(height: 16),
          _FeatureCard(
            iconPath: 'assets/images/icon_realtime.png',
            title: 'Real-time Recognition',
            description:
                'Instant gesture detection and translation into text or speech.',
          ),
          SizedBox(height: 16),
          _FeatureCard(
            iconPath: 'assets/images/icon_ai.png',
            title: 'AI-Powered Accuracy',
            description:
                'Advanced machine learning for precise gesture interpretation.',
          ),
          SizedBox(height: 16),
          _FeatureCard(
            iconPath: 'assets/images/icon_universal.png',
            title: 'Universal Access',
            description: 'Designed for everyone, regardless of ability.',
          ),
        ],
      ),
    );
  }

  Widget _buildHowItWorksSection() {
    return Container(
      padding: const EdgeInsets.all(24.0),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('How It Works',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          SizedBox(height: 24),
          _HowItWorksStep(
              number: '1',
              title: 'Launch Camera',
              description: 'Open app and position your hands'),
          _HowItWorksStep(
              number: '2',
              title: 'Make Gestures',
              description: 'Perform hand signs naturally'),
          _HowItWorksStep(
              number: '3',
              title: 'Instant Translation',
              description: 'See real-time text conversion'),
        ],
      ),
    );
  }

  Widget _buildUserStoriesSection() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.0),
            child: Text('User Stories',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 180,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: const [
                _UserStoryCard(
                  avatarPath: 'assets/images/sarah.jpg',
                  name: 'Sarah M.',
                  role: 'Student',
                  story:
                      '"HandWave has transformed how I communicate with my deaf classmates. It’s incredibly intuitive!"',
                ),
                _UserStoryCard(
                  avatarPath: 'assets/images/sarah.jpg',
                  name: 'David L.',
                  role: 'Developer',
                  story:
                      '"As a developer, the accuracy of the AI model is impressive. A game-changer for accessibility apps."',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =======================================================
  // NEW WIDGET METHOD FOR THE LOGIN BUTTON
  // =======================================================
  Widget _buildGetStartedSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24.0, 24.0, 24.0, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElevatedButton(
            onPressed: () {
              // This line requires that you have a '/main' route defined in your main.dart
              // It behaves the same as the 'skip' button
              Navigator.pushReplacementNamed(context, '/main');
              print("Login button clicked, navigating to /main");
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0A2FAA), // A nice blue color
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 5,
              shadowColor: Colors.blue.withOpacity(0.5),
            ),
            child: const Text(
              'Login',
              style: TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                  fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

// =======================================================
// HELPER WIDGETS (For use within this file only)
// =======================================================

class _FeatureCard extends StatelessWidget {
  final String iconPath;
  final String title;
  final String description;

  const _FeatureCard({
    required this.iconPath,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFFF5F5FA),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Image.asset(iconPath, height: 40),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(description,
                      style: const TextStyle(color: Colors.black54)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HowItWorksStep extends StatelessWidget {
  final String number;
  final String title;
  final String description;

  const _HowItWorksStep({
    required this.number,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: const Color(0xFF0A2FAA),
            child: Text(number,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(description,
                    style: const TextStyle(color: Colors.black54)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UserStoryCard extends StatelessWidget {
  final String avatarPath;
  final String name;
  final String role;
  final String story;

  const _UserStoryCard({
    required this.avatarPath,
    required this.name,
    required this.role,
    required this.story,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      margin: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Card(
        color: Colors.grey[100],
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundImage: AssetImage(avatarPath),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text(role,
                          style: const TextStyle(
                              color: Colors.black54, fontSize: 12)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Text(story,
                    style: const TextStyle(fontStyle: FontStyle.italic)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
