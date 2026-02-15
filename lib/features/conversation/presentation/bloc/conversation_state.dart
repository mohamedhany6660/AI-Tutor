import 'package:equatable/equatable.dart';
import '../../domain/entities/message.dart';

abstract class ConversationState extends Equatable {
  final List<Message> messages;
  const ConversationState({this.messages = const []});

  @override
  List<Object> get props => [messages];
}

class ConversationInitial extends ConversationState {}

class ConversationListening extends ConversationState {
  final String partialText;
  const ConversationListening({super.messages, this.partialText = ''});

  @override
  List<Object> get props => [messages, partialText];
}

class ConversationProcessing extends ConversationState {
  const ConversationProcessing({super.messages});
}

class ConversationSpeaking extends ConversationState {
  const ConversationSpeaking({super.messages});
}

class ConversationError extends ConversationState {
  final String message;
  const ConversationError(this.message, {super.messages});

  @override
  List<Object> get props => [message, messages];
}
