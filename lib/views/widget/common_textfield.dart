import 'package:emart_seller/const/const.dart';

Widget customTextField({
  required String label,
  required String hint,
  TextEditingController? controller,
  bool isdesc = false,
  bool ispass = false,
  TextInputType? keyboardType,
  Color bordelcolor = indigoAccent,
  Color color = mutedText,
  Color textColor = slateText,
  Color fillColor = white,
  Widget? prefixIcon,
  Widget? suffixIcon,
  String? Function(String?)? validator,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 6),
      TextFormField(
        style: TextStyle(color: textColor, fontSize: 14),
        maxLines: isdesc ? 4 : 1,
        obscureText: ispass,
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        decoration: InputDecoration(
          filled: true,
          fillColor: fillColor,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          isDense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          hintText: hint,
          hintStyle: TextStyle(color: color, fontSize: 14),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: cardBorder),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: cardBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: bordelcolor, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: red),
          ),
        ),
      ),
    ],
  );
}
