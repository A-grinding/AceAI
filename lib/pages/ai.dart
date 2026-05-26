import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import 'draw.dart';
import 'chathistory.dart';
import 'package:intl/intl.dart';

class topicArgs {
  final String name;
  topicArgs({this.name = "greeting"});
}

class AceAI extends StatefulWidget {
  final topicArgs args;
  const AceAI({super.key, required this.args});

  @override
  State<AceAI> createState() => _AceAI();
}

class _AceAI extends State<AceAI> {
  final texteditingcontroller1 = TextEditingController();

  late String name;
  var box = Hive.box("topicsBox");
  var chatbox = Hive.box("historyBox");

  late List<String> topics = box.get("topics", defaultValue: <String>[]) as List<String>;
  late List<Chats> chats;

  static const platform = MethodChannel("llama_channel");

  Future<String> generate(String query) async {
    final result = await platform.invokeMethod("generate", {
      "prompt": query,
    });
    return result;
  }

  @override
  void initState() {
    super.initState();

    name = widget.args.name;

    chats = (chatbox.get(name, defaultValue: <Chats>[]) as List)
        .cast<Chats>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (chats.isEmpty) {
        topics = ["greeting"];

        List<Chats> chats = [
          Chats(
            sender: "ai",
            message: "hello, how can i help you?",
          )
        ];

        chatbox.put("greeting", chats);
        box.put("topics", topics);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.transparent,

      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/acewallpaper.png"),
            fit: BoxFit.contain,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                physics: BouncingScrollPhysics(),
                itemCount: chats.length,
                itemBuilder: (context, index) {
                  return Align(
                    alignment: chats[index].sender == "ai" ? Alignment.centerLeft : Alignment.centerRight,
                    child: Container(
                      margin: EdgeInsets.all(10),
                      padding: EdgeInsets.all(10),
                      constraints: BoxConstraints(maxWidth: 250),
                      decoration: BoxDecoration(
                        color: chats[index].sender == "ai" ? Colors.white : Colors.black,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white),
                      ),
                      child: Text(
                        chats[index].message,
                        style: TextStyle(
                          color: chats[index].sender == "ai" ? Colors.black : Colors.white,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          height: 80,
          color: Colors.black,
          child: Row(
            children: [
              IconButton(
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    builder: (BuildContext sheetContext) {
                      return DrawDrawer(
                        transferFunc: (String topic) {
                          Navigator.of(sheetContext).pop();
                          setState(() {
                            name = topic;
                            chats = (chatbox.get(name,
                                        defaultValue: <Chats>[]) as List)
                                    .cast<Chats>();
                          });
                        },
                      );
                    },
                  );
                },
                icon: Icon(Icons.message_outlined),
                color: Colors.white,
              ),

              Expanded(
                child: TextField(
                  controller: texteditingcontroller1,
                  maxLines: null,
                  decoration: InputDecoration(
                    hintText: "Let's Share!....",
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ),

              IconButton(
                onPressed: () async {
                  if (texteditingcontroller1.text.trim().isEmpty) return;

                  Chats newChat = Chats(
                    sender: "user",
                    message: texteditingcontroller1.text,
                  );

                  chats.add(newChat);

                  String reply = await generate(newChat.message);

                  Chats aiChat = Chats(sender: "ai", message: reply);
                  chats.add(aiChat);

                  setState(() {
                    if (name == "greeting") {
                      String new_topic = texteditingcontroller1.text;
                      topics.add(new_topic);
                      box.put("topics", topics);
                      name = new_topic;
                      chatbox.put(name, chats);
                      texteditingcontroller1.clear();
                    }
                  });
                  chatbox.put(name, chats);
                  texteditingcontroller1.clear();
                },
                icon: Icon(Icons.send),
                color: Colors.white,
              ),
            ],
          ),
        ),
      ),
    );
  }
}