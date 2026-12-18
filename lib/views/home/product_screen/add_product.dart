import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/controller/product_controller.dart';
import 'package:emart_seller/views/home/product_screen/component/product_drop_down.dart';
import 'package:emart_seller/views/home/product_screen/component/product_images.dart';
import 'package:emart_seller/views/widget/app_network_image.dart';
import 'package:emart_seller/views/widget/common_textfield.dart';
import 'package:emart_seller/views/widget/loading_indicator.dart';
import 'package:emart_seller/views/widget/ourButton.dart';
import 'package:get/get.dart';

class AddProduct extends StatefulWidget {
  final DocumentSnapshot? productDoc;
  const AddProduct({super.key, this.productDoc});

  @override
  State<AddProduct> createState() => _AddProductState();
}

class _AddProductState extends State<AddProduct> {
  final _formKey = GlobalKey<FormState>();
  final ProductController controller = Get.find<ProductController>();

  bool get isEditing => widget.productDoc != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      controller.populateForEdit(widget.productDoc!);
    }
  }

  Future<void> _saveProduct() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (controller.categoryValue.value.isEmpty) {
      VxToast.show(context, msg: 'Please select a category');
      return;
    }
    FocusScope.of(context).unfocus();
    controller.isloading(true);
    try {
      await controller.uploadImage();
      if (!mounted) return;
      if (isEditing) {
        await controller.updateProduct(widget.productDoc!.id, context);
      } else {
        await controller.uploadProduct(context);
      }
      if (mounted) Get.back();
    } catch (e) {
      controller.isloading(false);
      if (mounted) VxToast.show(context, msg: e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        backgroundColor: scaffoldBg,
        appBar: AppBar(
          leading: const BackButton(color: slateText),
          title: Text(
            isEditing ? 'Edit Product' : 'Add Product',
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
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: controller.isloading.value
                ? SizedBox(height: 48, child: loadingIndicator())
                : commonButton(
                    title: isEditing ? 'Update Product' : 'Publish Product',
                    onPress: _saveProduct,
                  ),
          ),
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Basic Details',
                        style: TextStyle(
                          color: slateText,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      customTextField(
                        hint: "e.g. Wireless Headphones",
                        label: "Product Name",
                        controller: controller.pNameController,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Product name is required'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      customTextField(
                        hint: "Describe key features, material, sizing...",
                        label: "Description",
                        isdesc: true,
                        controller: controller.pDescController,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Description is required'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: customTextField(
                              hint: "e.g. 1499",
                              label: "Price (Rs.)",
                              keyboardType: TextInputType.number,
                              controller: controller.pPriceController,
                              validator: (v) {
                                final n = double.tryParse((v ?? '').trim());
                                if (n == null || n <= 0) {
                                  return 'Enter valid price';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: customTextField(
                              hint: "e.g. 25",
                              label: "Stock Quantity",
                              keyboardType: TextInputType.number,
                              controller: controller.pQuentityController,
                              validator: (v) {
                                final n = int.tryParse((v ?? '').trim());
                                if (n == null || n < 0) {
                                  return 'Enter valid qty';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Category',
                        style: TextStyle(
                          color: slateText,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ProductDropdown(
                        "Category",
                        controller.categoryList,
                        controller.categoryValue,
                        controller,
                      ),
                      const SizedBox(height: 14),
                      ProductDropdown(
                        "SubCategory",
                        controller.subcategoryList,
                        controller.subcategoryValue,
                        controller,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Color Variants & Images',
                        style: TextStyle(
                          color: slateText,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Select colors below, then upload up to 3 photos for each selected color.',
                        style: TextStyle(color: mutedText, fontSize: 12),
                      ),
                      const SizedBox(height: 12),
                      // Active selected colors strip
                      Obx(
                        () => Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: controller.selectedColors.map((cVal) {
                            final isActive =
                                controller.activeColor.value == cVal;
                            final count = (controller.colorImagesMap[cVal] ?? [])
                                .where((e) => e != null)
                                .length;
                            return InkWell(
                              onTap: () => controller.activeColor.value = cVal,
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: isActive ? indigoSoft : scaffoldBg,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color:
                                        isActive ? indigoAccent : cardBorder,
                                    width: isActive ? 1.5 : 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 16,
                                      height: 16,
                                      decoration: BoxDecoration(
                                        color: Color(cVal),
                                        shape: BoxShape.circle,
                                        border: Border.all(color: cardBorder),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '$count/3 photos',
                                      style: TextStyle(
                                        color: isActive
                                            ? indigoAccent
                                            : slateText,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    if (controller.selectedColors.length > 1) ...[
                                      const SizedBox(width: 6),
                                      GestureDetector(
                                        onTap: () => controller
                                            .removeColorVariant(cVal),
                                        child: const Icon(
                                          Icons.close,
                                          size: 14,
                                          color: mutedText,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 14),
                      // 3 Image slots for the active color
                      Obx(
                        () {
                          final slots = controller.activeImages;
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: List.generate(3, (index) {
                              final item = index < slots.length
                                  ? slots[index]
                                  : null;
                              if (item == null) {
                                return ProductImages(
                                  label: '${index + 1}',
                                  onPress: () =>
                                      controller.pickImage(index, context),
                                );
                              }
                              return Stack(
                                children: [
                                  InkWell(
                                    onTap: () =>
                                        controller.pickImage(index, context),
                                    borderRadius: BorderRadius.circular(12),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: item is File
                                          ? Image.file(
                                              item,
                                              width: 96,
                                              height: 96,
                                              fit: BoxFit.cover,
                                            )
                                          : appNetworkImage(
                                              item.toString(),
                                              width: 96,
                                              height: 96,
                                              fit: BoxFit.cover,
                                            ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: InkWell(
                                      onTap: () =>
                                          controller.removeImageAt(index),
                                      child: Container(
                                        padding: const EdgeInsets.all(3),
                                        decoration: const BoxDecoration(
                                          color: Colors.black54,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.close,
                                          color: white,
                                          size: 14,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }),
                          );
                        },
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Add / Switch Color Palette',
                        style: TextStyle(
                          color: slateText,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Obx(
                        () => Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: List.generate(colorUtil.length, (index) {
                            final cVal = colorUtil[index].toARGB32();
                            final isSelected =
                                controller.selectedColors.contains(cVal);
                            final isActive =
                                controller.activeColor.value == cVal;
                            return GestureDetector(
                              onTap: () => controller.selectOrAddColor(cVal),
                              child: Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: colorUtil[index],
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isActive
                                        ? indigoAccent
                                        : (isSelected
                                            ? green
                                            : cardBorder),
                                    width: isActive ? 3 : (isSelected ? 2 : 1),
                                  ),
                                ),
                                child: isSelected
                                    ? const Icon(
                                        Icons.check,
                                        color: white,
                                        size: 18,
                                      )
                                    : null,
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
