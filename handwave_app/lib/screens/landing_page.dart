import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage>
    with SingleTickerProviderStateMixin {
  // A single controller to manage the entire animation sequence.
  late AnimationController _controller;

  // We'll have separate animations for each element, all driven by the same controller.
  late Animation<double> _logoFadeAnimation;
  late Animation<double> _logoScaleAnimation;
  late Animation<double> _textFadeAnimation;
  late Animation<double> _buttonFadeAnimation;

  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();

    // The total duration for the entire entrance sequence.
    // Adjust this to match the feel of your audio.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500), // 2.5 seconds total
    );

    // --- Animation Definitions using Intervals ---
    // An Interval allows an animation to run during a specific portion of the controller's duration.

    // Logo Animation (from 0% to 50% of the duration)
    // It will fade in and scale up at the same time.
    _logoFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.50, curve: Curves.easeIn),
      ),
    );
    _logoScaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.60,
            curve: Curves.elasticOut), // Bouncy effect
      ),
    );

    // Text Animation (from 40% to 80% of the duration)
    // It starts as the logo is finishing its animation.
    _textFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.40, 0.80, curve: Curves.easeIn),
      ),
    );

    // Button Animation (from 70% to 100% of the duration)
    // It appears last, as the final call to action.
    _buttonFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.70, 1.0, curve: Curves.easeIn),
      ),
    );

    // Start the audio and the animation at the same time.
    _playIntroSound();
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _playIntroSound() {
    _audioPlayer.play(AssetSource('audio/intro-sound-2-269294.mp3'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A2FAA),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // We combine multiple animation widgets by nesting them.
            FadeTransition(
              opacity: _logoFadeAnimation,
              child: ScaleTransition(
                scale: _logoScaleAnimation,
                child: Image.asset(
                  'assets/images/logo_icon.png',
                  width: 150,
                  height: 150,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 15),
            // The text now fades in.
            FadeTransition(
              opacity: _textFadeAnimation,
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Hand',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 48,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                  Text(
                    'Wave',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 50),
            // The button also fades in.
            FadeTransition(
              opacity: _buttonFadeAnimation,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF0A2FAA),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                  textStyle: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                onPressed: () {
                  // No sound needed here, or a very short click if you prefer.
                  Navigator.pushNamed(context, '/signup');
                },
                child: const Text('Get Started'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
