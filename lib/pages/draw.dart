import 'package:ace/pages/ai.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'chathistory.dart';

class DrawDrawer extends StatefulWidget{
  // final BuildContext context;
  final Function(String topic) transferFunc;
  const DrawDrawer({super.key, required this.transferFunc});

  @override
  State<DrawDrawer> createState() => _DrawDrawer(); 
}

class _DrawDrawer extends State<DrawDrawer>{
  final texteditingcontroller1 = TextEditingController();
  late String topic;
  var box = Hive.box("topicsBox");
  var chatbox = Hive.box("historyBox");
  late List<String> topics;
  void initState(){
    super.initState();
    try{
      topics = box.get("topics") ?? [];
    }
    catch(e){
      List<String> topics = ["greeting"];
      List<Chats> chats = [];
      chats.add(Chats(sender: "ai", message: "hello, how can i help you?"));
      chatbox.put("greeting",chats);
      box.put("topics", topics);
    }
  }

  @override
  Widget build(BuildContext context){
    return Container(
      height: 400,
      decoration: BoxDecoration(
        color: Colors.blueGrey.shade900,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white, width:2)
      ),
      
      child: Column(
        children: [
          ElevatedButton(onPressed: (){
            Navigator.pop(context);
          }, child: Text("Close")),
          Expanded(
            child: ListView.builder(
              itemCount: topics.length,
              itemBuilder: (context, index){
                return GestureDetector(
                  onTap: () {
                    topic = topics[index];
                    widget.transferFunc(topic);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.blueGrey.shade900,
                      
                      border: Border.all(color: Colors.white, width: 1)
                     ),
                     margin: EdgeInsets.all(10),
                     child: Padding(
                       padding: const EdgeInsets.all(8.0),
                       child: Text(topics[index], style: TextStyle(color: Colors.white, fontSize: 18),),
                      ),
                    
                  ),
                );
              }
            ),
          )
        ],
      ),
    );
  }
} 