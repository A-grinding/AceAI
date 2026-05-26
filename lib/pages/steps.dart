import 'package:flutter/material.dart';
import 'dart:async';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';



void main() {
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    home: Steps(),
  ));
}

class Steps extends StatefulWidget {
  @override
  _StepsState createState() => _StepsState();
}

class _StepsState extends State<Steps> with SingleTickerProviderStateMixin {
  late Stream<StepCount> _stepCountStream;
  late Stream<PedestrianStatus> _pedestrianStatusStream;

  String _status = '?';
  int _steps = 0;

  late AnimationController _controller;
  late Animation<double> _animation;

  bool permission = true;

  double twoPi = 3.1415926535897932 * 2;
  int stepGoal = 10000;

  TextEditingController goalController = TextEditingController();

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 500),
    );

    _animation = Tween<double>(begin: 0, end: 1).animate(_controller);

    initPlatformState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void onStepCount(StepCount event) {
    setState(() {
      _steps = event.steps;
    });
  }

  void onPedestrianStatusChanged(PedestrianStatus event) {
    setState(() {
      _status = event.status;
    });
  }

  void onPedestrianStatusError(error) {
    setState(() {
      _status = 'Not available';
    });
  }

  void onStepCountError(error) {
    setState(() {
      _steps = 0;
    });
  }

  Future<bool> _checkPermission() async {
    bool granted = await Permission.activityRecognition.isGranted;

    if (!granted) {
      granted = await Permission.activityRecognition.request() ==
          PermissionStatus.granted;
      
    }

    return granted;
  }

  Future<void> initPlatformState() async {
    bool granted = await _checkPermission();

    if (!granted) {
      permission = await _checkPermission() ;
      setState(() {});
      return;
    }

    _pedestrianStatusStream = Pedometer.pedestrianStatusStream;
    _pedestrianStatusStream.listen(onPedestrianStatusChanged)
        .onError(onPedestrianStatusError);

    _stepCountStream = Pedometer.stepCountStream;
    _stepCountStream.listen(onStepCount)
        .onError(onStepCountError);
  }

  Future<void> goalSetter() async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Set Step Goal"),
        content: TextField(
          controller: goalController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(hintText: "10000"),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text("Save"),
          )
        ],
      ),
    );

    if (goalController.text.isNotEmpty) {
      setState(() {
        stepGoal = int.tryParse(goalController.text) ?? stepGoal;
      });
    }
  }

  Widget buildCard(String emoji, String value) {
    return Expanded(
      child: Card(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min, 
            children: [
              Text(emoji, style: TextStyle(fontSize: 22)),
              SizedBox(height: 6),
              Text(value, style: TextStyle(color: Colors.black)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double progress = (_steps / stepGoal).clamp(0, 1);
    double sweep = progress * twoPi;

    if (!permission) {
      return Container(
        color: Colors.black,
        child: Center(
          
          child: Column(
            children: [
              Text(
                "Permission Denied",
                style: TextStyle(color: Colors.white, fontSize: 20),
              ),
              SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Text("The App might not run until all necessary permissions are granted. We only take the necessary permissions to provide you with best experiece", style: TextStyle(color: Colors.white),),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  await Permission.activityRecognition.request();
                  setState(() {              

                  });
                },
                child: Text("Grant Permission"),
              )
            ],
          ),
        ),
      );
    }

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.black,
      body: ListView( 
        padding: EdgeInsets.all(20),
        children: [
          AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  ShaderMask(
                    shaderCallback: (rect) {
                      return SweepGradient(
                        startAngle: 0,
                        endAngle: twoPi,
                        stops: [progress, progress],
                        colors: [Colors.white, Colors.black],
                      ).createShader(rect);
                    },
                    child: Container(
                      width: 250,
                      height: 250,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        image: DecorationImage(
                          image: AssetImage("assets/footsteps.png"),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: goalSetter,
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black,
                      ),
                      child: Center(
                        child: Text(
                          "$_steps",
                          style: TextStyle(
                            fontSize: 26,
                            color: Colors.amber,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

          SizedBox(height: 30),
          Row(
            children: [
              buildCard("🔥", "${(0.045 * _steps).toStringAsFixed(1)} Kcal"),
              buildCard("👟", "$_steps Steps"),
              buildCard("📏", "${(0.0008 * _steps).toStringAsFixed(2)} Km"),
            ],
          ),
        ],
      ),
    );
  }
}