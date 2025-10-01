import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz/bloc/quiz_event.dart';
import 'package:quiz/bloc/quiz_state.dart';

import '../models/question_model.dart';

class QuizBloc extends Bloc<QuizEvent, QuizState> {
  QuizBloc() : super(QuizState()) {

    on<LoadQuestionsEvent>(_onLoadQuestionsEvent);

    on<SelectQuestionEvent>((event, emit) async {
      emit(state.copyWith(selectedOptionIndex: event.selectIndex));
    });

    on<TrueCountEvent>((event, emit) async {
      emit(state.copyWith(trueCount: event.trueCount));
    });

    on<FalseCountEvent>((event, emit) async {
      emit(state.copyWith(falseCount: event.falseCount));
    });

    on<NextButtonEvent>((event, emit) async {
      emit(state.copyWith(selectedOptionIndex: event.count));
    });

    on<PreviousButtonEvent>((event, emit) async {
      emit(state.copyWith(selectedOptionIndex: event.count));
    });

    on<EndQuestionEvent>((event, emit) async {
      emit(state.copyWith(end: event.end));
    });
  }

  Future<void> _onLoadQuestionsEvent(
    LoadQuestionsEvent event,
    Emitter<QuizState> emit,
  ) async {
    try {
      final loadedQuestions = await _loadQuestions();
      emit(state.copyWith(questionList: loadedQuestions, selectIndex: 0));
    } catch (e) {
      print('BLoC Error: Could not load questions: $e');
    }
  }

  Future _loadQuestions() async {
    try {
      // 1. Load the raw JSON string from assets/questions.json
      final jsonString = await rootBundle.loadString(
        'assets/questions_data.json',
      );

      // 2. Decode the raw string into a Dart List<dynamic>
      final List<dynamic> jsonList = json.decode(jsonString);

      // 3. Map each dynamic object to your strongly typed QuestionModel
      List list = jsonList.map((e) => QuestionModel.fromJson(e)).toList();
      print('${list[0].runtimeType}');
      return list;
    } catch (e) {
      // Throw an exception if loading/parsing fails
      throw Exception('Failed to load and parse quiz data: $e');
    }
  }
}
