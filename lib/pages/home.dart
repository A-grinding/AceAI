import 'package:ace/pages/steps.dart';
import 'package:flutter/material.dart';
import 'ai.dart';
import 'health.dart';
import 'package:google_nav_bar/google_nav_bar.dart';

void main() {
  runApp(const Ace());
}

class Ace extends StatefulWidget {
  const Ace({super.key});

  @override
  State<Ace> createState() => _AceState();
}

class _AceState extends State<Ace> {
  int _selectedIndex = 1;

  final List<Widget> _widgetOptions = <Widget>[
    AceAI(args: topicArgs(name: "greeting")),
    Steps(),
  ];

  List<String> titles = [
    "Ace AI",
    "Ace Health",
  ];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        resizeToAvoidBottomInset: true,
        body: Container(
          color: Colors.black,
          child: SafeArea(
            child: Container(
              margin: EdgeInsets.only(top: 50),
              color: Colors.black,
              child: Column(
                children: [
                  SizedBox(
                    height: 70,
                    child: Align(
                      alignment: Alignment.center,
                      child: ListView.builder(
                        shrinkWrap: true,
                        scrollDirection: Axis.horizontal,
                        physics: BouncingScrollPhysics(),
                        itemCount: titles.length,
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedIndex = index;
                              });
                            },
                            child: AnimatedContainer(
                              duration: Duration(milliseconds: 600),
                              margin: EdgeInsets.all(5),
                              height: 60,
                              width: 160,
                              decoration: BoxDecoration(
                                color: _selectedIndex == index
                                    ? Colors.white
                                    : Colors.black,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: _selectedIndex == index
                                      ? Colors.white
                                      : Colors.black,
                                  width: _selectedIndex == index ? 3 : 1,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  titles[index],
                                  style: TextStyle(
                                    color: _selectedIndex == index
                                        ? Colors.black
                                        : Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      margin: EdgeInsets.only(top: 20),
                      color: Colors.black,
                      child: _widgetOptions.elementAt(_selectedIndex),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}