import 'package:quiz/models/question_model.dart';

class QuizState {
  int? selectedOptionIndex;
  List<QuestionModel>? questionList;
  int? trueCount;
  int? falseCount;
  bool? end;

  QuizState({
    this.selectedOptionIndex = -1,
    this.questionList,
    this.trueCount = 0,
    this.falseCount = 0,
    this.end = false,
  });

  QuizState copyWith({
    int? selectedOptionIndex,
    List<QuestionModel>? questionList,
    int? trueCount,
    int? falseCount,
    bool? end,
  }) => QuizState(
    selectedOptionIndex: selectedOptionIndex ?? this.selectedOptionIndex,
    questionList: questionList ?? this.questionList,
    trueCount: trueCount ?? this.trueCount,
    falseCount: falseCount ?? this.falseCount,
    end: end ?? this.end,
  );
}
