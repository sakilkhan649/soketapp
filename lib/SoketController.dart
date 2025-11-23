import 'package:get/get.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

import 'Model.dart';

class SocketController extends GetxController {
  late IO.Socket socket;

  var isConnected = false.obs;
  var messages = <Message>[].obs;  // এখন Message object রাখবে

  @override
  void onInit() {
    super.onInit();
    connectToServer();
  }

  void connectToServer() {
    socket = IO.io('http://localhost:3000', <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
    });

    // যখন connect হবে
    socket.onConnect((_) {
      print('Connected!');
      isConnected.value = true;
    });

    // যখন disconnect হবে
    socket.onDisconnect((_) {
      print('Disconnected!');
      isConnected.value = false;
    });

    // নতুন message আসলে
    socket.on('message', (data) {
      messages.add(Message(
        id: data['id'],
        text: data['text'],
        isMine: false,  // server থেকে আসছে
        time: DateTime.now(),
      ));
    });

    // কেউ message edit করলে
    socket.on('messageEdited', (data) {
      String msgId = data['id'];
      String newText = data['text'];

      // সেই message খুঁজে বের করুন
      int position = messages.indexWhere((msg) => msg.id == msgId);
      if (position != -1) {
        messages[position].text = newText;  // text বদলে দিন
        messages.refresh();  // UI update করুন
      }
    });

    socket.connect();
  }

  // Message পাঠানো
  void sendMessage(String text) {
    if (text.isEmpty) return;

    // Unique ID তৈরি করুন (সময় ব্যবহার করে)
    String msgId = DateTime.now().millisecondsSinceEpoch.toString();

    // নিজের list এ add করুন
    messages.add(Message(
      id: msgId,
      text: text,
      isMine: true,  // আমি পাঠাচ্ছি
      time: DateTime.now(),
    ));

    // Server এ পাঠান
    socket.emit('message', {
      'id': msgId,
      'text': text,
    });
  }

  // Message Edit করা - এইটা নতুন function
  void editMessage(String messageId, String newText) {
    if (newText.isEmpty) return;

    // message খুঁজে বের করুন
    int position = messages.indexWhere((msg) => msg.id == messageId);

    // যদি পাওয়া যায় এবং আমার message হয়
    if (position != -1 && messages[position].isMine) {
      // লেখা বদলে দিন
      messages[position].text = newText;
      messages.refresh();  // UI update

      // Server কে জানান
      socket.emit('editMessage', {
        'id': messageId,
        'text': newText,
      });
    }
  }

  // Message Delete করা
  void deleteMessage(String messageId) {
    int position = messages.indexWhere((msg) => msg.id == messageId);

    if (position != -1 && messages[position].isMine) {
      messages.removeAt(position);  // list থেকে মুছে দিন

      // Server কে জানান
      socket.emit('deleteMessage', {'id': messageId});
    }
  }

  void clearMessages() {
    messages.clear();
  }

  @override
  void onClose() {
    socket.dispose();
    super.onClose();
  }
}