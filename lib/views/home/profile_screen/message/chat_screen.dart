import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/services/store_services.dart';
import 'package:emart_seller/views/home/profile_screen/message/component/chat_controller.dart';
import 'package:emart_seller/views/home/profile_screen/message/component/sender_bubble.dart';
import 'package:emart_seller/views/widget/loading_indicator.dart';
import 'package:get/get.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ChatController());

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        leading: const BackButton(color: slateText),
        title: Text(
          controller.freindName,
          style: const TextStyle(
            color: slateText,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: cardBorder),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(
              () {
                if (controller.isLoading.value ||
                    controller.chatDocId.value.isEmpty) {
                  return loadingIndicator();
                }
                return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream:
                      StoreServices.getUserMessage(controller.chatDocId.value),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return loadingIndicator();
                    }
                    final docs = snapshot.data!.docs;
                    if (docs.isEmpty) {
                      return const Center(
                        child: Text(
                          'Send a message to start the conversation',
                          style: TextStyle(color: mutedText),
                        ),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        return senderBubble(docs[index].data());
                      },
                    );
                  },
                );
              },
            ),
          ),
          Container(
            color: cardBg,
            padding: EdgeInsets.fromLTRB(
                12, 8, 8, MediaQuery.of(context).padding.bottom + 8),
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: controller.msgController,
                    textInputAction: TextInputAction.send,
                    onFieldSubmitted: (val) {
                      controller.sendMsg(val);
                      controller.msgController.clear();
                    },
                    decoration: InputDecoration(
                      isDense: true,
                      filled: true,
                      fillColor: scaffoldBg,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 11),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(color: cardBorder),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(color: cardBorder),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(color: indigoAccent),
                      ),
                      hintText: 'Type a message...',
                      hintStyle: const TextStyle(color: mutedText),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: indigoAccent,
                    foregroundColor: white,
                  ),
                  onPressed: () {
                    controller.sendMsg(controller.msgController.text);
                    controller.msgController.clear();
                  },
                  icon: const Icon(Icons.send_rounded, size: 20),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
