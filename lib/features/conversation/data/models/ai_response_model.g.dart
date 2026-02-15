// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AIResponseModel _$AIResponseModelFromJson(Map<String, dynamic> json) =>
    AIResponseModel(
      reply: json['reply'] as String,
      mistake: json['mistake'] as String?,
      correction: json['correction'] as String?,
      explanation: json['explanation'] as String?,
      betterSentence: json['better_sentence'] as String?,
      nextQuestion: json['next_question'] as String?,
    );

Map<String, dynamic> _$AIResponseModelToJson(AIResponseModel instance) =>
    <String, dynamic>{
      'reply': instance.reply,
      'mistake': instance.mistake,
      'correction': instance.correction,
      'explanation': instance.explanation,
      'better_sentence': instance.betterSentence,
      'next_question': instance.nextQuestion,
    };
