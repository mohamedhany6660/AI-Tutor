import 'package:equatable/equatable.dart';
import 'correction.dart';

enum MessageSender { user, ai }

class Message extends Equatable {
  final String id;
  final String text; // The content of the message
  final MessageSender sender;
  final DateTime timestamp;
  final Correction?
  correction; // Only present if sender is AI and there was a mistake

  const Message({
    required this.id,
    required this.text,
    required this.sender,
    required this.timestamp,
    this.correction,
  });

  @override
  List<Object?> get props => [id, text, sender, timestamp, correction];
}
