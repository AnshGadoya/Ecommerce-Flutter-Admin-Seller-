import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/views/widget/appbar_widget.dart';

Widget senderBubble(Map<String, dynamic> data) {
  final ts = data['created_on'];
  final dt = ts is Timestamp ? ts.toDate() : DateTime.now();
  final time = formatTimeShort(dt);
  final isMe = data['uid'] == currentUid;

  return Align(
    alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
    child: Container(
      constraints: const BoxConstraints(maxWidth: 280),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isMe ? indigoAccent : cardBg,
        border: isMe ? null : Border.all(color: cardBorder),
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(16),
          topRight: const Radius.circular(16),
          bottomLeft: Radius.circular(isMe ? 16 : 4),
          bottomRight: Radius.circular(isMe ? 4 : 16),
        ),
      ),
      child: Column(
        crossAxisAlignment:
            isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(
            (data['msg'] ?? '').toString(),
            style: TextStyle(
              color: isMe ? white : slateText,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            time,
            style: TextStyle(
              color: isMe ? Colors.white70 : mutedText,
              fontSize: 10,
            ),
          ),
        ],
      ),
    ),
  );
}
