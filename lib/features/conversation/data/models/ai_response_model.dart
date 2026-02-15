import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/correction.dart';
import '../../domain/entities/message.dart';

part 'ai_response_model.g.dart';

@JsonSerializable()
class AIResponseModel {
  @JsonKey(name: 'reply')
  final String reply;

  @JsonKey(name: 'mistake')
  final String? mistake;

  @JsonKey(name: 'correction')
  final String? correction;

  @JsonKey(name: 'explanation')
  final String? explanation;

  @JsonKey(name: 'better_sentence')
  final String? betterSentence;

  @JsonKey(name: 'next_question')
  final String? nextQuestion;

  AIResponseModel({
    required this.reply,
    this.mistake,
    this.correction,
    this.explanation,
    this.betterSentence,
    this.nextQuestion,
  });

  factory AIResponseModel.fromJson(Map<String, dynamic> json) =>
      _$AIResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$AIResponseModelToJson(this);

  /// maps to Domain Entity
  Message toDomain() {
    Correction? domainCorrection;
    if (mistake != null && correction != null) {
      domainCorrection = Correction(
        original: mistake!,
        corrected: correction!,
        explanation: explanation ?? '',
        betterSentence: betterSentence ?? '',
      );
    }

    // We append the next question to the reply for the main text, or keep it separate?
    // Let's keep the main text as the reply.
    return Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(), // Temp ID
      text: reply + (nextQuestion != null ? ' $nextQuestion' : ''),
      sender: MessageSender.ai,
      timestamp: DateTime.now(),
      correction: domainCorrection,
    );
  }
}
