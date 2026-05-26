import 'package:flutter/material.dart';

class AceHealth extends StatefulWidget{
  const AceHealth({super.key});
  @override
  State<AceHealth> createState() => _AceHealth();
} 
class _AceHealth extends State<AceHealth>{

  @override
  Widget build(BuildContext context){
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
          title: const Text("Ace Health", style: TextStyle(color: Colors.white),),
          backgroundColor: Colors.black,
        ),
        body: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(image: AssetImage("assets/acewallpaper.png"),
            fit: BoxFit.fill)
          )
        ),
      ),
    );
  }
}