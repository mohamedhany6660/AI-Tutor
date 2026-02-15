import 'dart:typed_data';
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/message.dart';
import '../../domain/repositories/conversation_repository.dart';
import '../datasources/openai_service.dart';

class ConversationRepositoryImpl implements ConversationRepository {
  final OpenAIService openAIService;
  // Should also inject TTS service here

  ConversationRepositoryImpl({required this.openAIService});

  @override
  Future<Either<Failure, Message>> sendMessage(String text) async {
    try {
      final model = await openAIService.getResponse(text);
      return Right(model.toDomain());
    } on Failure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Uint8List>> getTextToSpeech(String text) async {
    // Placeholder for TTS implementation
    // Ideally use flutter_tts which plays directly, or an API that returns bytes.
    // If using API (e.g., OpenAI TTS), we would call apiClient here.
    return Right(Uint8List(0));
  }
}
