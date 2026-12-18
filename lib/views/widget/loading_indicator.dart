import 'package:emart_seller/const/const.dart';

Widget loadingIndicator({Color circlecolor = indigoAccent}) {
  return Center(
    child: CircularProgressIndicator(
      valueColor: AlwaysStoppedAnimation<Color>(circlecolor),
    ),
  );
}
