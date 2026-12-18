import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/controller/product_controller.dart';
import 'package:get/get.dart';

Widget ProductDropdown(
  String hint,
  List<String> list,
  RxString dropvalue,
  ProductController controller,
) {
  return Obx(
    () => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          hint,
          style: const TextStyle(
            color: slateText,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          decoration: BoxDecoration(
            color: white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: cardBorder),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              hint: Text(
                'Select $hint',
                style: const TextStyle(color: mutedText, fontSize: 14),
              ),
              value: list.contains(dropvalue.value) ? dropvalue.value : null,
              isExpanded: true,
              borderRadius: BorderRadius.circular(14),
              items: list.map((e) {
                return DropdownMenuItem<String>(
                  value: e,
                  child: Text(
                    e,
                    style: const TextStyle(color: slateText, fontSize: 14),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value == null) return;
                if (hint == 'Category') {
                  controller.subcategoryValue.value = '';
                  controller.popularSubcategories(value);
                }
                dropvalue.value = value;
              },
            ),
          ),
        ),
      ],
    ),
  );
}
