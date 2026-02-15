import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/voice_service.dart';
import '../../domain/usecases/send_message.dart';
import '../../domain/entities/message.dart';
import 'conversation_state.dart';

class ConversationCubit extends Cubit<ConversationState> {
  final SendMessage sendMessageUseCase;
  final VoiceService voiceService;

  ConversationCubit({
    required this.sendMessageUseCase,
    required this.voiceService,
  }) : super(ConversationInitial());

  Future<void> initSession() async {
    try {
      final initialized = await voiceService.init();
      if (!initialized) {
        emit(
          const ConversationError(
            "Could not initialize audio. Please check:\n1. Microphone permissions\n2. Internet connection\n3. Google App installed (Android)",
          ),
        );
        return;
      }
      startListening();
    } catch (e) {
      emit(ConversationError("Initialization crashed: $e"));
    }
  }

  Future<void> startListening() async {
    emit(ConversationListening(messages: state.messages));
    try {
      await voiceService.startListening(
        onResult: (text) {
          // Update UI with what we hear so far
          emit(
            ConversationListening(messages: state.messages, partialText: text),
          );

          // You might need logic here to decide when to stop if rely on pauseFor
          // But usually onDone triggers stop.
          // For now, let's keep it simple: we wait for the service to decide it's done or we manually stop?
          // actually VoiceService calls onResult for partials.
          // We need to know if it's final.
          // Refactor VoiceService slightly in next step to pass 'isFinal'.
        },
        onDone: () {
          // This is tricky. VoiceService needs to pass the final text.
          // Let's assume onResult gave us the last text.
          // We'll rely on a manual "Stop" or the service's pause detection.
        },
      );
    } catch (e) {
      emit(ConversationError("Audio Error: $e", messages: state.messages));
    }
  }

  /// New method for manual text input (Fallback)
  Future<void> sendManualMessage(String text) async {
    _handleUserSpeech(text);
  }

  Future<void> _handleUserSpeech(String text) async {
    // 1. Add User Message
    final userMsg = Message(
      id: DateTime.now().toString(),
      text: text,
      sender: MessageSender.user,
      timestamp: DateTime.now(),
    );
    final newMessages = List<Message>.from(state.messages)..add(userMsg);

    emit(ConversationProcessing(messages: newMessages));

    // 2. Send to AI
    final result = await sendMessageUseCase(SendMessageParams(text: text));

    result.fold(
      (failure) =>
          emit(ConversationError(failure.message, messages: newMessages)),
      (aiResponse) async {
        final withAiMsg = List<Message>.from(newMessages)..add(aiResponse);
        emit(ConversationSpeaking(messages: withAiMsg));

        // 3. Speak Response
        await voiceService.speak(
          aiResponse.text,
          onComplete: () {
            // 4. Back to Listening
            startListening();
          },
        );
      },
    );
  }

  void stop() {
    voiceService.stopListening();
    voiceService.stopSpeaking();
  }
}
