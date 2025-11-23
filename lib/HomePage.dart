import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'Model.dart';
import 'SoketController.dart';

class ChatPage extends StatelessWidget {
  final SocketController controller = Get.put(SocketController());
  final TextEditingController textController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text('Socket Chat'),
          actions: [
            // Connection status
            Obx(() => Padding(
              padding: EdgeInsets.all(16),
              child: Icon(
                controller.isConnected.value ? Icons.wifi : Icons.wifi_off,
                color: controller.isConnected.value ? Colors.green : Colors.red,
              ),
            )),
          ],
        ),
        body: Column(
          children: [
            // ✅ Messages area
            Expanded(
              child: Obx(() {
                // যদি কোন message না থাকে
                if (controller.messages.isEmpty) {
                  return Center(
                    child: Text(
                      'কোন মেসেজ নেই\nমেসেজ পাঠান!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                // নতুন message এলে scroll নিচে নিয়ে যান
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (scrollController.hasClients) {
                    scrollController.jumpTo(scrollController.position.maxScrollExtent);
                  }
                });

                // ✅ Messages list - WhatsApp style with Popup Menu
                return ListView.builder(
                  controller: scrollController,
                  padding: EdgeInsets.all(8),
                  itemCount: controller.messages.length,
                  itemBuilder: (context, index) {
                    Message msg = controller.messages[index];

                    return Align(
                      alignment: msg.isMine ? Alignment.centerRight : Alignment.centerLeft,
                      child: InkWell(
                        onLongPress: () {
                          if (msg.isMine) {
                            // ✅ Popup menu দেখানো
                            showMenu(
                              context: context,
                              position: RelativeRect.fromLTRB(100, 300, 100, 0),
                              items: [
                                // Edit option
                                PopupMenuItem(
                                  child: Row(
                                    children: [
                                      Icon(Icons.edit, color: Colors.blue),
                                      SizedBox(width: 8),
                                      Text('Edit'),
                                    ],
                                  ),
                                  onTap: () {
                                    Future.delayed(Duration.zero, () => _showEditDialog(msg));
                                  },
                                ),
                                // Delete option
                                PopupMenuItem(
                                  child: Row(
                                    children: [
                                      Icon(Icons.delete, color: Colors.red),
                                      SizedBox(width: 8),
                                      Text('Delete'),
                                    ],
                                  ),
                                  onTap: () {
                                    Future.delayed(Duration.zero, () => _showDeleteDialog(msg.id));
                                  },
                                ),
                              ],
                            );
                          }
                        },
                        child: Container(
                          margin: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.7,
                          ),
                          decoration: BoxDecoration(
                            color: msg.isMine ? Colors.blue[100] : Colors.grey[300],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Message text
                              Text(
                                msg.text,
                                style: TextStyle(fontSize: 16),
                              ),

                              SizedBox(height: 4),

                              // Time
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(
                                    '${msg.time.hour}:${msg.time.minute.toString().padLeft(2, '0')}',
                                    style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              }),
            ),

            // ✅ Message input area
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              color: Colors.white,
              child: SafeArea(
                child: Row(
                  children: [
                    // Text input field
                    Expanded(
                      child: TextField(
                        controller: textController,
                        decoration: InputDecoration(
                          hintText: 'মেসেজ লিখুন...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                        ),
                        onSubmitted: (text) => _sendMessage(),
                      ),
                    ),

                    SizedBox(width: 8),

                    // Send button
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: Icon(Icons.send, color: Colors.white),
                        onPressed: _sendMessage,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ✅ Message পাঠানো
  void _sendMessage() {
    if (textController.text.trim().isNotEmpty) {
      controller.sendMessage(textController.text.trim());
      textController.clear();
    }
  }

  // ✅ Edit Dialog
  void _showEditDialog(Message msg) {
    TextEditingController editController = TextEditingController(text: msg.text);

    Get.defaultDialog(
      title: 'Message Edit করুন',
      content: Padding(
        padding: EdgeInsets.all(8.0),
        child: TextField(
          controller: editController,
          decoration: InputDecoration(
            hintText: 'নতুন লেখা লিখুন',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
      ),
      textConfirm: 'Save',
      textCancel: 'Cancel',
      confirmTextColor: Colors.white,
      onConfirm: () {
        if (editController.text.trim().isNotEmpty) {
          controller.editMessage(msg.id, editController.text.trim());
          Get.back();
        }
      },
      onCancel: () => Get.back(),
    );
  }

  // ✅ Delete confirmation
  void _showDeleteDialog(String msgId) {
    Get.defaultDialog(
      title: 'Delete করবেন?',
      middleText: 'এই message মুছে ফেলতে চান?',
      textConfirm: 'Delete',
      textCancel: 'Cancel',
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      onConfirm: () {
        controller.deleteMessage(msgId);
        Get.back();
      },
    );
  }
}