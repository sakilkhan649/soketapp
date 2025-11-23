// message_model.dart ফাইল
class Message {
  String id;          // প্রতিটি message এর আলাদা নাম্বার
  String text;        // message এর লেখা
  bool isMine;        // আমি পাঠিয়েছি নাকি অন্যজন?
  DateTime time;      // কখন পাঠানো হয়েছে

  Message({
    required this.id,
    required this.text,
    required this.isMine,
    required this.time,
  });
}