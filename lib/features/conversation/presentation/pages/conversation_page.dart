import 'package:ai_tutor/features/conversation/presentation/widgets/chat_avatar_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/conversation_cubit.dart';
import '../bloc/conversation_state.dart';
import '../../../../core/di/injection_container.dart';

class ConversationPage extends StatefulWidget {
  const ConversationPage({super.key});

  @override
  State<ConversationPage> createState() => _ConversationPageState();
}

class _ConversationPageState extends State<ConversationPage> {
  final ConversationCubit _cubit = sl<ConversationCubit>();
  final TextEditingController _textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cubit.initSession();
  }

  @override
  void dispose() {
    _cubit.stop();
    _cubit.close();
    _textController.dispose();
    super.dispose();
  }

  void _sendManualMsg() {
    if (_textController.text.isNotEmpty) {
      _cubit.sendManualMessage(_textController.text);
      _textController.clear();
      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Video call vibe
      // Add SafeArea to bottom to avoid keyboard overlap issues if we use text field
      resizeToAvoidBottomInset: true,
      body: BlocProvider(
        create: (_) => _cubit,
        child: Stack(
          children: [
            // 1. AI Avatar (Full Screen)
            const Positioned.fill(child: ChatAvatarWidget()),

            // 2. Status Indicator & Controls
            SafeArea(
              child: Column(
                children: [
                  _buildStatusHeader(),
                  const Spacer(),
                  _buildTranscriptArea(),
                  // Manual Input Area for Debugging
                  _buildManualInputArea(),
                ],
              ),
            ),

            // 3. Loading/Processing Overlay
            BlocBuilder<ConversationCubit, ConversationState>(
              builder: (context, state) {
                if (state is ConversationProcessing) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusHeader() {
    return BlocBuilder<ConversationCubit, ConversationState>(
      builder: (context, state) {
        String statusText;
        Color color;
        if (state is ConversationListening) {
          statusText = "Listening... 🎤";
          color = Colors.green;
        } else if (state is ConversationProcessing) {
          statusText = "Thinking... 🤖";
          color = Colors.blue;
        } else if (state is ConversationSpeaking) {
          statusText = "Sarah is speaking 🗣️";
          color = Colors.purple;
        } else if (state is ConversationError) {
          statusText = "Error ⚠️";
          color = Colors.red;
        } else {
          statusText = "Connecting...";
          color = Colors.grey;
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: Colors.black54,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.circle, size: 12, color: color),
                  const SizedBox(width: 8),
                  Text(
                    statusText,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
              if (state is ConversationError)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    state.message,
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTranscriptArea() {
    return BlocBuilder<ConversationCubit, ConversationState>(
      builder: (context, state) {
        // Show partial text if listening
        if (state is ConversationListening && state.partialText.isNotEmpty) {
          return Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.greenAccent.withOpacity(0.5)),
            ),
            child: Text(
              "Hearing: ${state.partialText}",
              style: const TextStyle(
                color: Colors.greenAccent,
                fontSize: 18,
                fontStyle: FontStyle.italic,
              ),
            ),
          );
        }

        if (state.messages.isEmpty) return const SizedBox.shrink();

        final lastMsg = state.messages.last;
        final isUser = lastMsg.sender.toString().contains('user');

        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.7),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isUser ? "You said:" : "Sarah said:",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                lastMsg.text,
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
              if (!isUser && lastMsg.correction != null) ...[
                const Divider(color: Colors.white54),
                Text(
                  "Correction: ${lastMsg.correction!.corrected}",
                  style: const TextStyle(
                    color: Colors.greenAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  lastMsg.correction!.explanation,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildManualInputArea() {
    return Container(
      padding: const EdgeInsets.all(8),
      color: Colors.black87,
      child: row(
        children: [
          Expanded(
            child: TextField(
              controller: _textController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: "Can't speak? Type here...",
                hintStyle: TextStyle(color: Colors.white54),
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onSubmitted: (_) => _sendManualMsg(),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send, color: Colors.blueAccent),
            onPressed: _sendManualMsg,
          ),
        ],
      ),
    );
  }

  // Helper for lower/upper case row
  Widget row({required List<Widget> children}) => Row(children: children);
}
