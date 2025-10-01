import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz/bloc/quiz_bloc.dart';
import 'package:quiz/bloc/theme/theme_bloc.dart';
import 'package:quiz/screens/home_screen/home_screen.dart';

import 'bloc/quiz_event.dart';

void main() {
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) {
            final quizBloc = QuizBloc();
            quizBloc.add(LoadQuestionsEvent());
            return quizBloc;
          },
        ),
        BlocProvider(create: (context) => ThemeBloc()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, state) {
        return MaterialApp(
          title: 'Flutter Demo',
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          themeMode: state.themeMode,
          home: HomeScreen(), // Example screen
        );
      },
    );
  }
}
