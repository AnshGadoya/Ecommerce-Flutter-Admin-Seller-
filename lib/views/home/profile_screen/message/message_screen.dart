import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/services/store_services.dart';
import 'package:emart_seller/views/home/profile_screen/message/chat_screen.dart';
import 'package:emart_seller/views/widget/appbar_widget.dart';
import 'package:emart_seller/views/widget/loading_indicator.dart';
import 'package:get/get.dart';

class MessageScreen extends StatelessWidget {
  const MessageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = currentUid;

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        leading: const BackButton(color: slateText),
        title: const Text(
          'Customer Messages',
          style: TextStyle(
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
      body: uid.isEmpty
          ? const Center(child: Text('Please sign in to view messages'))
          : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: StoreServices.getMessage(uid),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return loadingIndicator();
                }

                final docs =
                    List<QueryDocumentSnapshot<Map<String, dynamic>>>.from(
                        snapshot.data!.docs);
                docs.sort((a, b) {
                  final aTs = a.data()['created_on'];
                  final bTs = b.data()['created_on'];
                  if (aTs is Timestamp && bTs is Timestamp) {
                    return bTs.compareTo(aTs);
                  }
                  return 0;
                });

                if (docs.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.chat_bubble_outline_rounded,
                            size: 48, color: mutedText),
                        SizedBox(height: 10),
                        Text(
                          'No messages yet',
                          style: TextStyle(
                            color: slateText,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Customer inquiries will appear here.',
                          style: TextStyle(color: mutedText, fontSize: 13),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data();
                    final ts = data['created_on'];
                    final time = ts is Timestamp
                        ? formatTimeShort(ts.toDate())
                        : '';

                    // Determine the customer's name & ID from the chat doc
                    final usersMap = data['users'] as Map? ?? {};
                    final otherId = usersMap.keys
                        .firstWhere((k) => k != uid, orElse: () => '');
                    final customerName =
                        (data['sender_name'] ?? 'Customer').toString();

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Material(
                        color: cardBg,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: const BorderSide(color: cardBorder),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        onTap: () {
                          Get.to(
                            () => const ChatScreen(),
                            arguments: [customerName, otherId, doc.id],
                          );
                        },
                        leading: CircleAvatar(
                          radius: 24,
                          backgroundColor: indigoSoft,
                          child: Text(
                            customerName.isNotEmpty
                                ? customerName[0].toUpperCase()
                                : 'C',
                            style: const TextStyle(
                              color: indigoAccent,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        title: Text(
                          customerName,
                          style: const TextStyle(
                            color: slateText,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        subtitle: Text(
                          (data['last_msg'] ?? '').toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: mutedText,
                            fontSize: 13,
                          ),
                        ),
                        trailing: Text(
                          time,
                          style: const TextStyle(
                            color: mutedText,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    );
                  },
                );
              },
            ),
    );
  }
}
