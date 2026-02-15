import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../../features/conversation/presentation/pages/conversation_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  String _status = "Checking permissions...";

  @override
  void initState() {
    super.initState();
    _checkPermissionsAndNavigate();
  }

  Future<void> _checkPermissionsAndNavigate() async {
    // 1. Wait a bit for aesthetics
    await Future.delayed(const Duration(seconds: 2));

    setState(() => _status = "Verifying Microphone...");
    var micStatus = await Permission.microphone.status;
    if (!micStatus.isGranted) {
      micStatus = await Permission.microphone.request();
    }

    if (!micStatus.isGranted) {
      if (mounted) {
        setState(() => _status = "Microphone permission is required!");
        _showPermissionErrorDialog();
      }
      return;
    }

    if (mounted) {
      setState(() => _status = "Starting AI Tutor...");
      // Navigate to ConversationPage
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const ConversationPage()),
      );
    }
  }

  void _showPermissionErrorDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            title: const Text("Permission Required"),
            content: const Text(
              "This app needs microphone access to talk to the AI.",
            ),
            actions: [
              TextButton(
                onPressed: () => openAppSettings(),
                child: const Text("Open Settings"),
              ),
              TextButton(
                onPressed: () => _checkPermissionsAndNavigate(),
                child: const Text("Retry"),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
                  Icons.record_voice_over,
                  size: 100,
                  color: Colors.blueAccent,
                )
                .animate()
                .scale(duration: 600.ms, curve: Curves.easeInOut)
                .then(delay: 200.ms)
                .shake(duration: 400.ms),
            const SizedBox(height: 32),
            const Text(
              "BetterSpeak AI",
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ).animate().fadeIn(duration: 800.ms),
            const SizedBox(height: 16),
            Text(
              _status,
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 32),
            const CircularProgressIndicator(color: Colors.blueAccent),
          ],
        ),
      ),
    );
  }
}
