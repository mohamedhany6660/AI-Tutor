import 'package:equatable/equatable.dart';

class Correction extends Equatable {
  final String original; // What the user said (or the mistake part)
  final String corrected;
  final String explanation;
  final String betterSentence; // Optional complete rephrase

  const Correction({
    required this.original,
    required this.corrected,
    required this.explanation,
    required this.betterSentence,
  });

  @override
  List<Object> get props => [original, corrected, explanation, betterSentence];
}
