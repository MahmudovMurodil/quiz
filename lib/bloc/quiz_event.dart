import 'package:flutter/material.dart';

@immutable
sealed class QuizEvent {}

class LoadQuestionsEvent extends QuizEvent {}

class SelectQuestionEvent extends QuizEvent {
  final int selectedOptionIndex;

  SelectQuestionEvent({required this.selectedOptionIndex});
}

class TrueCountEvent extends QuizEvent {
  final int trueCount;

  TrueCountEvent({required this.trueCount});
}

class FalseCountEvent extends QuizEvent {
  final int falseCount;

  FalseCountEvent({required this.falseCount});
}

class NextButtonEvent extends QuizEvent {
  final int count;

  NextButtonEvent({required this.count});
}

class PreviousButtonEvent extends QuizEvent {
  final int count;

  PreviousButtonEvent({required this.count});
}

class BackButtonEvent extends QuizEvent{
  final bool hasBack;

  BackButtonEvent({required this.hasBack});
}

class EndQuestionEvent extends QuizEvent{
  final bool end;

  EndQuestionEvent({required this.end});
}


