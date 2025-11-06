import 'package:flutter/material.dart';
// Import the YouTube player package.
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

// --- Main Learn Screen ---

class LearnScreen extends StatefulWidget {
  const LearnScreen({super.key});

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  // Controller for the featured video on the main screen.
  late final YoutubePlayerController _youtubeController;

  // State for the feedback form (unchanged)
  String? _selectedIssueType = 'Misclassified Gesture';
  final List<String> _issueTypes = [
    'Misclassified Gesture',
    'Recognition is Slow',
    'UI/UX Problem',
    'Other'
  ];

  @override
  void initState() {
    super.initState();

    // The URL of the YouTube video you want to play.
    const videoUrl = 'https://youtu.be/nZeNt8VlOSw';

    // The package provides a handy function to get the video ID from any YouTube URL.
    final videoId = YoutubePlayer.convertUrlToId(videoUrl);

    if (videoId != null) {
      _youtubeController = YoutubePlayerController(
        initialVideoId: videoId,
        flags: const YoutubePlayerFlags(
          autoPlay: false, // Don't start playing automatically
          mute: false,
        ),
      );
    } else {
      // Handle the case where the URL is invalid.
      print("Error: Invalid YouTube URL");
      // Fallback to a default video.
      _youtubeController =
          YoutubePlayerController(initialVideoId: 'dQw4w9WgXcQ');
    }
  }

  @override
  void dispose() {
    _youtubeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Using YoutubePlayerBuilder to ensure the player UI updates correctly
    return YoutubePlayerBuilder(
      player: YoutubePlayer(controller: _youtubeController),
      builder: (context, player) {
        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: const Text('Learning & Help'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              _buildSectionHeader(context,
                  title: 'FSL Dictionary',
                  icon: Icons.library_books_outlined,
                  iconColor: theme.primaryColor),
              const SizedBox(height: 16),
              // Pass the player widget to the card builder
              _buildDictionaryCard(context, player),
              const SizedBox(height: 8),
              _buildViewAllSignsButton(context),
              const SizedBox(height: 32),
              _buildSectionHeader(context,
                  title: 'Troubleshooting Tips',
                  icon: Icons.lightbulb_outline,
                  iconColor: Colors.amber.shade700),
              const SizedBox(height: 16),
              _buildInfoTile(context,
                  icon: Icons.pan_tool_outlined,
                  iconColor: Colors.green,
                  title: 'Hand Positioning',
                  subtitle:
                      'Keep hands within frame and maintain proper distance from camera'),
              const SizedBox(height: 16),
              _buildInfoTile(context,
                  icon: Icons.error_outline,
                  iconColor: Colors.red,
                  title: 'Common Errors',
                  subtitle:
                      'Solutions for frequent recognition issues and mistakes'),
              const SizedBox(height: 32),
              _buildSectionHeader(context,
                  title: 'Feedback & Report',
                  icon: Icons.chat_bubble_outline,
                  iconColor: theme.primaryColor),
              const SizedBox(height: 8),
              Text('Help improve our AI by reporting misclassified gestures',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: Colors.grey[600])),
              const SizedBox(height: 24),
              _buildFeedbackForm(context),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(BuildContext context,
      {required String title,
      required IconData icon,
      required Color iconColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold)),
        Icon(icon, color: iconColor),
      ],
    );
  }

  Widget _buildDictionaryCard(BuildContext context, Widget player) {
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The 'player' widget is the YoutubePlayer we passed in.
          SizedBox(
            height: 200,
            child: player,
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Basic Greetings',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(
                    'Learn essential FSL greeting signs with this video demonstration.',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: Colors.grey[700])),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- MODIFIED ---: This button now navigates to the new AllSignsScreen.
  Widget _buildViewAllSignsButton(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: TextButton(
        onPressed: () {
          // Navigate to the new screen when the button is pressed.
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const AllSignsScreen(),
            ),
          );
        },
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('View All Signs',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor)),
            const SizedBox(width: 4),
            Icon(Icons.arrow_forward,
                color: Theme.of(context).primaryColor, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile(BuildContext context,
      {required IconData icon,
      required Color iconColor,
      required String title,
      required String subtitle}) {
    return ListTile(
      leading: Icon(icon, color: iconColor, size: 28),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[600])),
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _buildFeedbackForm(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Select Issue Type',
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedIssueType,
          items: _issueTypes
              .map((String value) =>
                  DropdownMenuItem<String>(value: value, child: Text(value)))
              .toList(),
          onChanged: (newValue) =>
              setState(() => _selectedIssueType = newValue),
          decoration: InputDecoration(
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
        ),
        const SizedBox(height: 16),
        Text('Description',
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextFormField(
          maxLines: 4,
          decoration: InputDecoration(
              hintText: 'Describe the issue...',
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Submit Report',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }
}

// --- ADDED ---: A data model for our video list.
class SignVideo {
  final String title;
  final String videoId;

  const SignVideo({required this.title, required this.videoId});
}

// --- ADDED ---: The new screen to display a list of all signs/videos.
class AllSignsScreen extends StatelessWidget {
  const AllSignsScreen({super.key});

  // Sample data. We use the same video ID as requested.
  // In a real app, these would be different videos.
  static final List<SignVideo> _allSigns = [
    const SignVideo(title: 'Hello / Goodbye', videoId: 'nZeNt8VlOSw'),
    const SignVideo(title: 'Thank You', videoId: 'nZeNt8VlOSw'),
    const SignVideo(title: 'Please', videoId: 'nZeNt8VlOSw'),
    const SignVideo(title: 'Sorry / Apology', videoId: 'nZeNt8VlOSw'),
    const SignVideo(title: 'Yes / No', videoId: 'nZeNt8VlOSw'),
    const SignVideo(title: 'Help', videoId: 'nZeNt8VlOSw'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All FSL Signs'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _allSigns.length,
        itemBuilder: (context, index) {
          return _VideoListItem(signVideo: _allSigns[index]);
        },
      ),
    );
  }
}

// --- ADDED ---: A stateful widget for each item in the video list.
// This is necessary because each YoutubePlayer needs its own controller.
class _VideoListItem extends StatefulWidget {
  final SignVideo signVideo;

  const _VideoListItem({required this.signVideo});

  @override
  State<_VideoListItem> createState() => _VideoListItemState();
}

class _VideoListItemState extends State<_VideoListItem> {
  late final YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      initialVideoId: widget.signVideo.videoId,
      flags: const YoutubePlayerFlags(
        autoPlay: false,
        mute: false,
        // Disable fullscreen button in a list view to avoid UI issues
        disableDragSeek: true,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.1),
      margin: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Using YoutubePlayerBuilder for robustness
          YoutubePlayerBuilder(
            player: YoutubePlayer(controller: _controller),
            builder: (context, player) {
              return SizedBox(
                height: 200,
                child: player,
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              widget.signVideo.title,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
