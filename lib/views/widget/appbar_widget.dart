import 'package:emart_seller/const/const.dart';

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec'
];

String formatDateShort(DateTime dt) {
  return '${_months[dt.month - 1]} ${dt.day}, ${dt.year}';
}

String formatTimeShort(DateTime dt) {
  final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
  final min = dt.minute.toString().padLeft(2, '0');
  final period = dt.hour >= 12 ? 'PM' : 'AM';
  return '$hour12:$min $period';
}

AppBar appBarWidget({required String title, List<Widget>? actions}) {
  return AppBar(
    backgroundColor: cardBg,
    automaticallyImplyLeading: false,
    title: Text(
      title,
      style: const TextStyle(
        color: slateText,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    ),
    actions: actions ??
        [
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: indigoSoft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                formatDateShort(DateTime.now()),
                style: const TextStyle(
                  color: indigoAccent,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
        ],
    bottom: const PreferredSize(
      preferredSize: Size.fromHeight(1),
      child: Divider(height: 1, color: cardBorder),
    ),
  );
}
