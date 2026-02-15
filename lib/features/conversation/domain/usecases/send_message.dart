
import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/message.dart';
import '../repositories/conversation_repository.dart';
import 'package:equatable/equatable.dart';

class SendMessage implements UseCase<Message, SendMessageParams> {
  final ConversationRepository repository;

  SendMessage(this.repository);

  @override
  Future<Either<Failure, Message>> call(SendMessageParams params) async {
    return await repository.sendMessage(params.text);
  }
}

class SendMessageParams extends Equatable {
  final String text;

  const SendMessageParams({required this.text});

  @override
  List<Object> get props => [text];
}
