import 'package:emart_seller/const/const.dart';

Widget normalText({
  required String text,
  Color color = white,
  double size = 14.0,
  int? maxLines,
  TextOverflow? overflow,
}) {
  return Text(
    text,
    maxLines: maxLines,
    overflow: overflow,
    style: TextStyle(
      color: color,
      fontSize: size,
      fontWeight: FontWeight.w400,
    ),
  );
}

Widget boldText({
  required String text,
  Color color = white,
  double size = 14.0,
  int? maxLines,
  TextOverflow? overflow,
}) {
  return Text(
    text,
    maxLines: maxLines,
    overflow: overflow,
    style: TextStyle(
      color: color,
      fontSize: size,
      fontWeight: FontWeight.w700,
    ),
  );
}
