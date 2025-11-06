import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  // --- MODIFICATION 1 of 4: ADD NEW CALLBACK PROPERTY ---
  final VoidCallback onNavigateToCamera;
  final VoidCallback onNavigateToProfile;
  final VoidCallback onNavigateToLearn;
  final VoidCallback onNavigateToDictionary; // <-- ADDED

  // --- MODIFICATION 2 of 4: UPDATE CONSTRUCTOR ---
  const HomeScreen({
    super.key,
    required this.onNavigateToCamera,
    required this.onNavigateToProfile,
    required this.onNavigateToLearn,
    required this.onNavigateToDictionary, // <-- ADDED
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/logo_icon.png',
              height: 28,
              color: theme.primaryColor,
            ),
            const SizedBox(width: 12),
            Text('HandWave', style: theme.appBarTheme.titleTextStyle),
          ],
        ),
        actions: const [],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        children: [
          const SizedBox(height: 24),
          _buildTranslationCard(context),
          const SizedBox(height: 32),
          _buildGettingStartedSection(context),
          const SizedBox(height: 32),
          // --- MODIFICATION 3 of 4: PASS THE NEW CALLBACK ---
          _buildQuickActionsSection(context),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  /// Builds the main card inviting the user to start translation.
  Widget _buildTranslationCard(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.08),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          children: [
            Image.asset(
              'assets/images/home.png',
              height: 100,
            ),
            const SizedBox(height: 20),
            Text(
              'Ready to Translate?',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Start communicating with sign language instantly',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.brightness == Brightness.light
                      ? Colors.grey[600]
                      : Colors.grey[400]),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: onNavigateToCamera,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0A2FAA),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                textStyle: theme.textTheme.labelLarge,
              ),
              child: const Text('Start Live Translation'),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the "Getting Started" section with a list of actions.
  Widget _buildGettingStartedSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Getting Started',
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 2,
          shadowColor: Colors.black.withOpacity(0.05),
          child: Column(
            children: [
              _buildInfoTile(
                context,
                icon: Icons.waving_hand_outlined,
                iconColor: Colors.blue.shade300,
                title: 'Learn the Alphabet',
                subtitle: 'Master basic sign language letters',
                onTap: onNavigateToLearn,
              ),
              const Divider(height: 1, indent: 70, endIndent: 20),
              _buildInfoTile(
                context,
                icon: Icons.lightbulb_outline,
                iconColor: Colors.red.shade300,
                title: 'How to Get Best Results',
                subtitle: 'Tips for accurate translation',
                onTap:
                    onNavigateToLearn, // Also navigates to learn screen for now
              ),
              const Divider(height: 1, indent: 70, endIndent: 20),
              _buildInfoTile(
                context,
                icon: Icons.person_outline,
                iconColor: Colors.green.shade400,
                title: 'Complete Your Profile',
                subtitle: 'Personalize your experience',
                onTap: onNavigateToProfile,
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Builds the "Quick Actions" section with two side-by-side cards.
  Widget _buildQuickActionsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              // --- MODIFICATION 4 of 4: CONNECT THE BUTTON'S ONTAP ---
              child: _buildQuickActionCard(
                context,
                icon: Icons.menu_book_outlined,
                iconColor: Colors.purple.shade300,
                title: 'Dictionary',
                subtitle: 'Browse signs',
                onTap: onNavigateToDictionary, // <-- CHANGED
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildQuickActionCard(
                context,
                icon: Icons.history,
                iconColor: Colors.orange.shade400,
                title: 'History',
                subtitle: 'Past translations',
                onTap: onNavigateToProfile,
              ),
            ),
          ],
        )
      ],
    );
  }

  /// Helper method for the list tiles in the "Getting Started" card.
  Widget _buildInfoTile(BuildContext context,
      {required IconData icon,
      required Color iconColor,
      required String title,
      required String subtitle,
      required VoidCallback onTap}) {
    final theme = Theme.of(context);
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      leading: CircleAvatar(
        backgroundColor: iconColor.withOpacity(0.15),
        foregroundColor: iconColor,
        child: Icon(icon),
      ),
      title: Text(title, style: theme.textTheme.titleMedium),
      subtitle: Text(subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.brightness == Brightness.light
                  ? Colors.grey[600]
                  : Colors.grey[400])),
      trailing:
          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
    );
  }

  /// Helper method for the cards in the "Quick Actions" section.
  Widget _buildQuickActionCard(BuildContext context,
      {required IconData icon,
      required Color iconColor,
      required String title,
      required String subtitle,
      required VoidCallback onTap}) {
    final theme = Theme.of(context);
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.05),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Column(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: iconColor.withOpacity(0.15),
                foregroundColor: iconColor,
                child: Icon(icon, size: 28),
              ),
              const SizedBox(height: 12),
              Text(title, style: theme.textTheme.titleSmall),
              const SizedBox(height: 4),
              Text(subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.brightness == Brightness.light
                          ? Colors.grey[600]
                          : Colors.grey[400])),
            ],
          ),
        ),
      ),
    );
  }
}
