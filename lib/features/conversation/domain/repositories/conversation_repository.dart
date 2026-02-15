import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/message.dart';
import 'dart:typed_data';

abstract class ConversationRepository {
  /// Sends the user's text to the AI and gets a structured response (Message).
  Future<Either<Failure, Message>> sendMessage(String text);

  /// Converts the AI's response text to audio.
  Future<Either<Failure, Uint8List>> getTextToSpeech(String text);
}
