import 'package:ace/pages/steps.dart';
import 'package:flutter/material.dart';
import 'pages/home.dart';
import 'pages/health.dart';
import 'pages/ai.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'pages/chathistory.dart'; 



void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(ChatsAdapter());
  await Hive.openBox("topicsBox");
  await Hive.openBox("historyBox");
  runApp(const MyApp());
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Ace(),
      routes: {
        '/health': (context) => Steps(),

      },
      onGenerateRoute: (settings) {
        if (settings.name == '/ai') {
          final args = settings.arguments as topicArgs;
          return MaterialPageRoute(
            builder: (context) => AceAI(args: args), 
          );
        }
        return null;
      },
    );
  }
}