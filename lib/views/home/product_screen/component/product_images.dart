import 'package:emart_seller/const/const.dart';

Widget ProductImages({required String label, VoidCallback? onPress}) {
  return InkWell(
    onTap: onPress,
    borderRadius: BorderRadius.circular(12),
    child: Container(
      width: 96,
      height: 96,
      decoration: BoxDecoration(
        color: lightGrey,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cardBorder),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.add_photo_alternate_outlined,
              color: indigoAccent, size: 26),
          const SizedBox(height: 4),
          Text(
            'Image $label',
            style: const TextStyle(
              color: mutedText,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}
