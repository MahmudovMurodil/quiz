import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz/bloc/quiz_bloc.dart';
import 'package:quiz/bloc/quiz_event.dart';
import 'package:quiz/bloc/quiz_state.dart';

import '../../bloc/theme/theme_bloc.dart';
import '../../models/question_model.dart';
import '../result_screen/result_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void dispose() {
    bloc.close();
    timer?.cancel();

    super.dispose();
  }

  @override
  void initState() {
    startTimer();

    bloc.add(LoadQuestionsEvent());

    super.initState();
  }

  final bloc = QuizBloc();
  Timer? timer;

  static const int initialTime = 1 * 600;
  int remainingTime = initialTime;

  void startTimer() {
    timer?.cancel(); // Clear any existing timer
    timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (remainingTime > 0) {
        setState(() {
          remainingTime--;
        });
      } else {
        timer.cancel();
        bloc.add(EndQuestionEvent(end: true));
      }
    });
  }

  void resetTimer() {
    timer?.cancel();
    setState(() {
      remainingTime = initialTime;
    });
  }

  String formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds
        .toString()
        .padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      child: Scaffold(
        body: BlocProvider.value(
          value: bloc,
          child: BlocConsumer<QuizBloc, QuizState>(
            listener: (context, state) {
              if (state.end == true) {
                var x =
                    questionList.length -
                        (state.trueCount ?? 0) -
                        (state.falseCount ?? 0);

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        ResultScreen(
                          (state.trueCount ?? 0),
                          (state.falseCount ?? 0) + x,
                        ),
                  ),
                );
              }
            },
            builder: (context, state) {
              if (state.questionList == null) {
                return const Center(child: CircularProgressIndicator());
              }
              final questionList = state.questionList!;

              if (state.selectedOptionIndex! >= questionList.length) {
                return const Center(
                  child: Text('Quiz completed or index error.'),
                );
              }

              return SafeArea(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: Row(
                                children: [
                                  IconButton(
                                    iconSize: 30,
                                    onPressed: () {
                                      showDialog(
                                        context: context,
                                        builder: (BuildContext context) {
                                          return AlertDialog(
                                            backgroundColor: Colors.white,
                                            title: Column(
                                              children: [
                                                Center(
                                                  child: Icon(
                                                    Icons.question_mark,
                                                    color: Colors.blue,
                                                    size: 60,
                                                  ),
                                                ),
                                                Center(
                                                  child: Text(
                                                    "Do you actually want to complete the test? Unmarked test answers are considered errors.",
                                                    style: TextStyle(
                                                      color: Colors.grey,
                                                      fontSize: 15,
                                                    ),
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ),
                                                SizedBox(height: 50),
                                                Row(
                                                  mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceAround,
                                                  children: [
                                                    InkWell(
                                                      onTap: () {
                                                        Navigator.pop(context);
                                                      },
                                                      child: Container(
                                                        width: 100,
                                                        height: 40,
                                                        decoration: BoxDecoration(
                                                          color:
                                                          Colors.grey[400],
                                                          borderRadius:
                                                          BorderRadius.all(
                                                            Radius.circular(
                                                              10,
                                                            ),
                                                          ),
                                                        ),
                                                        child: Center(
                                                          child: const Text(
                                                            "Return",
                                                            style: TextStyle(
                                                              color:
                                                              Colors.black,
                                                              fontSize: 15,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    InkWell(
                                                      onTap: () {
                                                        var x =
                                                            questionList
                                                                .length -
                                                                (state
                                                                    .trueCount ??
                                                                    0) -
                                                                (state
                                                                    .falseCount ??
                                                                    0);

                                                        Navigator
                                                            .pushReplacement(
                                                          context,
                                                          MaterialPageRoute(
                                                            builder: (
                                                                context) =>
                                                                ResultScreen(
                                                                  (state
                                                                      .trueCount ??
                                                                      0),
                                                                  (state
                                                                      .falseCount ??
                                                                      0) +
                                                                      x,
                                                                ),
                                                          ),
                                                        );
                                                      },
                                                      child: Container(
                                                        width: 100,
                                                        height: 40,
                                                        decoration: BoxDecoration(
                                                          color:
                                                          Colors.red[400],
                                                          borderRadius:
                                                          BorderRadius.all(
                                                            Radius.circular(
                                                              10,
                                                            ),
                                                          ),
                                                        ),
                                                        child: Center(
                                                          child: Text(
                                                            "End Test",
                                                            style: TextStyle(
                                                              color:
                                                              Colors.white,
                                                              fontSize: 15,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                            content: Text(""),
                                            actions: <Widget>[],
                                          );
                                        },
                                      );
                                    },
                                    icon: const Icon(Icons.arrow_back),
                                  ),
                                  IconButton(
                                    iconSize: 30,
                                    onPressed: () {
                                      context.read<ThemeBloc>().add(
                                        ToggleThemeEvent(),
                                      );
                                    },
                                    icon: const Icon(Icons.nightlight_outlined),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              width: 100,
                              height: 35,
                              decoration: BoxDecoration(
                                color: Colors.grey[400],
                                borderRadius: const BorderRadius.all(
                                  Radius.circular(20),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceAround,
                                children: [
                                  Icon(
                                    Icons.timer,
                                    size: 30,
                                    color: Colors.blue,
                                  ),
                                  Text(
                                    formatTime(remainingTime),
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: SizedBox(
                          height: 70,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: questionList.length,
                            itemBuilder: (context, index) {
                              Color backgroundColor;

                              if (questionList[index].selectedAnswerIndex ==
                                  questionList[index].correctAnswerIndex) {
                                backgroundColor =
                                    Colors.green; // Correct answer
                              } else {
                                backgroundColor = Colors.red; //
                              }
                              if (questionList[index].selectedAnswerIndex == -1) {
                                backgroundColor = Colors.white;
                              }

                              Color textColor = Colors.white;
                              if (backgroundColor == Colors.white) {
                                textColor = Colors.black;
                              }

                              return InkWell(
                                onTap: () {
                                  setState(() {
                                    bloc.add(
                                      SelectQuestionEvent(selectIndex: index),
                                    );
                                  });
                                },
                                child: Column(
                                  children: [
                                    Builder(
                                      builder: (context) {
                                        if ((state.selectIndex ?? 0) == index) {
                                          return Icon(
                                            Icons.arrow_drop_down,
                                            color: Colors.blue,
                                          );
                                        }
                                        return SizedBox();
                                      },
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4.0,
                                      ),
                                      child: Container(
                                        width: 45,
                                        height: 45,
                                        decoration: BoxDecoration(
                                          color: backgroundColor,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          border: Border.all(
                                            color: Colors.grey,
                                            width: 1,
                                          ),
                                        ),
                                        child: Center(
                                          child: Text(
                                            (index + 1).toString(),
                                            style: TextStyle(
                                              color: textColor,
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(22.0),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.blue),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Question ${questionList[state.selectIndex ?? 0]
                                    .id}:\n${questionList[state.selectIndex ??
                                    0].question}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              ('Select the correct answer from the options below:'),
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                            SizedBox(height: 8),
                            // _buildAnswerContainer(
                            //   1,
                            //   questionList[state.selectIndex ?? 0].options[0],
                            //   Colors.white,
                            //   getOptionColor(questionList[state.selectIndex ?? 0] as QuestionModel, 1),
                            //   // questionList[state.selectIndex ?? 0]
                            //   //     .selectedAnswerIndex == 1 ? questionList[state
                            //   //     .selectIndex ?? 0].correctAnswerIndex == 1
                            //   //     ? Colors.green
                            //   //     : Colors.red
                            //   //     : Colors.black,
                            //   bloc,
                            // ),
                            _buildAnswerContainer(2,
                              questionList[state.selectIndex ?? 0].options[1],
                              Colors.white,
                              questionList[state.selectIndex ?? 0]
                                  .selectedAnswerIndex == 2
                                  ? questionList[state.selectIndex ?? 0]
                                  .correctAnswerIndex == 2
                                  ? Colors.green
                                  : Colors.red
                                  : Colors.black,
                              bloc,
                            ),
                            // _buildAnswerContainer(
                            //   3,
                            //   questionList[state.selectIndex ?? 0].options[2],
                            //   Colors.white,
                            //   questionList[state.selectIndex ?? 0]
                            //       .selectedAnswerIndex == 3
                            //       ? questionList[state.selectIndex ?? 0].correctAnswerIndex == 3
                            //       ? Colors.green
                            //       : Colors.red
                            //       : Colors.black,
                            //   bloc,
                            // ),
                            // _buildAnswerContainer(
                            //   4,
                            //   questionList[state.selectIndex ?? 0].options[3],
                            //   Colors.white,
                            //   questionList[state.selectIndex ?? 0]
                            //       .selectedAnswerIndex == 4
                            //       ? questionList[state.selectIndex ?? 0].correctAnswerIndex == 4
                            //       ? Colors.green
                            //       : Colors.red
                            //       : Colors.black,
                            //   bloc,
                            // ),
                            SizedBox(height: 20),

                            Builder(
                              builder: (context) {
                                if ((state.selectIndex ?? 0) + 1 ==
                                    questionList.length) {
                                  return Center(
                                    child: Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                      children: [
                                        IconButton(
                                          onPressed: () {
                                            setState(() {
                                              if ((state.selectIndex ?? 0) >
                                                  0) {
                                                bloc.add(
                                                  SelectQuestionEvent(
                                                    selectIndex:
                                                    state.selectIndex ??
                                                        0 - 1,
                                                  ),
                                                );
                                              }
                                            });
                                          },
                                          icon: Icon(Icons.arrow_back),
                                        ),
                                        InkWell(
                                          onTap: () {
                                            var x =
                                                questionList.length -
                                                    (state.trueCount ?? 0) -
                                                    (state.falseCount ?? 0);

                                            Navigator.pushReplacement(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    ResultScreen(
                                                      (state.trueCount ?? 0),
                                                      (state.falseCount ?? 0) +
                                                          x,
                                                    ),
                                              ),
                                            );
                                          },
                                          child: Container(
                                            width: 150,
                                            height: 50,
                                            decoration: BoxDecoration(
                                              color: Colors.blue,
                                              borderRadius: BorderRadius.all(
                                                Radius.circular(10),
                                              ),
                                            ),
                                            child: Center(
                                              child: Text(
                                                "End Test",
                                                style: TextStyle(
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }
                                return Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          IconButton(
                                            onPressed: () {
                                              setState(() {
                                                if ((state.selectIndex ?? 0) >
                                                    0) {
                                                  bloc.add(
                                                    PreviousButtonEvent(
                                                      count:
                                                      (state.selectIndex ??
                                                          0) -
                                                          1,
                                                    ),
                                                  );
                                                }
                                              });
                                            },
                                            icon: Icon(Icons.arrow_back),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      '${(state.selectIndex ?? 0) +
                                          1}/${questionList.length}',
                                      style: TextStyle(fontSize: 16),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.end,
                                        children: [
                                          IconButton(
                                            onPressed: () {
                                              setState(() {
                                                if ((state.selectIndex ?? 0) <
                                                    questionList.length - 1) {
                                                  bloc.add(
                                                    NextButtonEvent(
                                                      count:
                                                      (state.selectIndex ??
                                                          0) +
                                                          1,
                                                    ),
                                                  );
                                                }
                                              });
                                            },
                                            icon: Icon(Icons.arrow_forward),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

Widget _buildAnswerContainer(int optionKey,
    String optionText,
    Color bgColor,
    Color textColor,
    QuizBloc bloc,) {
  print("Rebuilding answer container for answerKey: $optionKey");
  return BlocConsumer<QuizBloc, QuizState>(
    bloc: bloc,
    listener: (context, state) {},
    builder: (context, state) {
      bool isSelected =
          questionList[state.selectIndex ?? 0].selectedAnswerIndex == optionKey;
      bool isCorrect =
          questionList[state.selectIndex ?? 0].correctAnswerIndex == optionKey;
      bool isAnswered =
          questionList[state.selectIndex ?? 0].selectedAnswerIndex != -1;

      Color backgroundColor;
      if (isAnswered) {
        if (isCorrect) {
          backgroundColor = Colors.green;
        } else if (isSelected) {
          backgroundColor = Colors.red;
        } else {
          backgroundColor = Colors.white;
        }
      } else {
        backgroundColor = Colors.white;
      }

      Color answerTextColor = isAnswered && (isSelected || isCorrect)
          ? Colors.white
          : Colors.black;

      return InkWell(
        onTap: () {
          if (!isAnswered) {
            questionList[state.selectIndex ?? 0].selectedAnswerIndex = optionKey;

            int trueCount = 0;
            int falseCount = 0;

            for (var question in questionList) {
              if (question.selectedAnswerIndex != -1) {
                if (question.selectedAnswerIndex ==
                    question.correctAnswerIndex) {
                  trueCount++;
                } else {
                  falseCount++;
                }
              }
            }

            bloc.add(TrueCountEvent(trueCount: trueCount));
            bloc.add(FalseCountEvent(falseCount: falseCount));
          }
        },
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4.0),
          padding: const EdgeInsets.all(12.0),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Text(
                '$optionKey  ',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              Expanded(
                child: Text(
                  optionText,
                  style: TextStyle(fontSize: 16, color: answerTextColor),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

// Color getOptionColor(QuestionModel currentQuestion, int optionIndex) {
//   if (currentQuestion.selectedAnswerIndex == optionIndex) {
//     // This option was selected by the user
//     if (currentQuestion.correctAnswerIndex == optionIndex) {
//       return Colors.green; // Selected and correct
//     } else {
//       return Colors.red; // Selected but incorrect
//     }
//   } else {
//     // This option was not selected by the user
//     // You might have different logic here if you want to show the correct answer
//     // even if not selected, after the user has made a choice.
//     // For now, let's assume unselected options are a default color.
//     return Colors.black; // Or Colors.grey, or your default option color
//   }
}
