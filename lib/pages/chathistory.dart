import 'package:hive/hive.dart';

part 'chathistory.g.dart';

@HiveType(typeId: 0)
class Chats{
  @HiveField(0)
  final String sender;

  @HiveField(1)
  final String message;

  Chats({required this.sender, required this.message});

}