import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/conversation_cubit.dart';
import '../bloc/conversation_state.dart';

class ChatAvatarWidget extends StatelessWidget {
  const ChatAvatarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ConversationCubit, ConversationState>(
      builder: (context, state) {
        final isSpeaking = state is ConversationSpeaking;

        return Center(
          child: Container(
            width: 200,
            height: 200,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.blueGrey,
            ),
            child:
                isSpeaking
                    ? const Icon(Icons.face, size: 100, color: Colors.white)
                        .animate(onPlay: (controller) => controller.repeat())
                        .shake(duration: 300.ms, hz: 4) // Talking effect
                    : const Icon(Icons.face, size: 100, color: Colors.white),
          ),
        );
      },
    );
  }
}
