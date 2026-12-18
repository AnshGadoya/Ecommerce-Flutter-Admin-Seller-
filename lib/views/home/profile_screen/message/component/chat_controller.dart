import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/controller/home_controller.dart';
import 'package:get/get.dart';

class ChatController extends GetxController {
  final chats = firestore.collection(chatsCollection);

  late final String freindName;
  late final String freindId;
  late final String senderName;
  late final String currentId;

  final msgController = TextEditingController();

  var chatDocId = ''.obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is List && args.length >= 2) {
      freindName = (args[0] ?? 'Customer').toString();
      freindId = (args[1] ?? '').toString();
      if (args.length >= 3 && args[2] != null) {
        chatDocId.value = args[2].toString();
      }
    } else {
      freindName = 'Customer';
      freindId = '';
    }
    senderName = Get.isRegistered<HomeController>()
        ? Get.find<HomeController>().userName.value
        : 'Seller';
    currentId = currentUid;

    if (chatDocId.value.isEmpty && freindId.isNotEmpty) {
      getChatId();
    }
  }

  Future<void> getChatId() async {
    isLoading(true);
    try {
      final snapshot = await chats
          .where('users.$currentId', isEqualTo: null)
          .get();

      QueryDocumentSnapshot<Map<String, dynamic>>? existing;
      for (final doc in snapshot.docs) {
        final users = doc.data()['users'];
        if (users is Map && users.containsKey(freindId)) {
          existing = doc;
          break;
        }
      }

      if (existing != null) {
        chatDocId.value = existing.id;
      } else {
        final docRef = await chats.add({
          'created_on': FieldValue.serverTimestamp(),
          'last_msg': '',
          'users': {freindId: null, currentId: null},
          'toId': freindId,
          'fromId': currentId,
          'freind_name': senderName,
          'sender_name': freindName,
        });
        chatDocId.value = docRef.id;
      }
    } finally {
      isLoading(false);
    }
  }

  Future<void> sendMsg(String msg) async {
    final trimmed = msg.trim();
    if (trimmed.isEmpty || chatDocId.value.isEmpty) return;

    await chats.doc(chatDocId.value).update({
      'created_on': FieldValue.serverTimestamp(),
      'last_msg': trimmed,
      'toId': freindId,
      'fromId': currentId,
    });
    await chats.doc(chatDocId.value).collection(messagesCollection).doc().set({
      'created_on': FieldValue.serverTimestamp(),
      'msg': trimmed,
      'uid': currentId,
    });
  }
}
