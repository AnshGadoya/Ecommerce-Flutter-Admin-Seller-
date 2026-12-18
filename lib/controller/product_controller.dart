import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/controller/home_controller.dart';
import 'package:emart_seller/models/category_model.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class ProductController extends GetxController {
  var isloading = false.obs;

  final pNameController = TextEditingController();
  final pDescController = TextEditingController();
  final pPriceController = TextEditingController();
  final pQuentityController = TextEditingController();

  var categoryList = <String>[].obs;
  var subcategoryList = <String>[].obs;

  List<Category> category = [];
  var pImagesLinks = <String>[];
  var pColorImagesLinks = <String, List<String>>{};

  // Selected color variants (ARGB32 ints) & currently active color for image editing
  var selectedColors = <int>[].obs;
  var activeColor = 0.obs;
  // Map<colorInt, List<dynamic>> where each list has 3 slots (File, String, or null)
  var colorImagesMap = <int, List<dynamic>>{}.obs;

  var categoryValue = ''.obs;
  var subcategoryValue = ''.obs;

  List<dynamic> get activeImages =>
      colorImagesMap[activeColor.value] ?? [null, null, null];

  Future<void> getCategories() async {
    if (category.isNotEmpty) return;
    final data = await rootBundle.loadString("lib/services/category_model.json");
    final cat = categoryModelFromJson(data);
    category = cat.categories;
  }

  void popularCategories() {
    categoryList.clear();
    for (final item in category) {
      categoryList.add(item.name);
    }
  }

  void popularSubcategories(String cat) {
    subcategoryList.clear();
    final data = category.where((element) => element.name == cat).toList();
    if (data.isEmpty) return;
    for (final sub in data.first.subcategory) {
      subcategoryList.add(sub);
    }
  }

  void selectOrAddColor(int colorVal) {
    if (!selectedColors.contains(colorVal)) {
      selectedColors.add(colorVal);
      colorImagesMap[colorVal] = List<dynamic>.filled(3, null);
    }
    activeColor.value = colorVal;
    colorImagesMap.refresh();
  }

  void removeColorVariant(int colorVal) {
    if (selectedColors.length <= 1) return;
    selectedColors.remove(colorVal);
    colorImagesMap.remove(colorVal);
    if (activeColor.value == colorVal) {
      activeColor.value = selectedColors.first;
    }
    colorImagesMap.refresh();
  }

  void resetForm() {
    pNameController.clear();
    pDescController.clear();
    pPriceController.clear();
    pQuentityController.clear();
    categoryValue.value = '';
    subcategoryValue.value = '';
    subcategoryList.clear();
    pImagesLinks.clear();
    pColorImagesLinks.clear();

    final defaultColor = colorUtil.first.toARGB32();
    selectedColors.assignAll([defaultColor]);
    activeColor.value = defaultColor;
    colorImagesMap.assignAll({
      defaultColor: List<dynamic>.filled(3, null),
    });
  }

  Future<void> populateForEdit(DocumentSnapshot doc) async {
    await getCategories();
    popularCategories();

    final data = doc.data() as Map<String, dynamic>? ?? {};
    pNameController.text = (data['p_name'] ?? '').toString();
    pDescController.text = (data['p_description'] ?? '').toString();
    pPriceController.text = (data['p_prices'] ?? '').toString();
    pQuentityController.text = (data['p_quentity'] ?? '').toString();

    final cat = (data['p_categories'] ?? '').toString();
    if (categoryList.contains(cat)) {
      categoryValue.value = cat;
      popularSubcategories(cat);
      final sub = (data['p_subcategories'] ?? '').toString();
      if (subcategoryList.contains(sub)) {
        subcategoryValue.value = sub;
      } else {
        subcategoryValue.value = '';
      }
    } else {
      categoryValue.value = '';
      subcategoryValue.value = '';
    }

    final rawColors = (data['p_color'] as List? ?? []).whereType<int>().toList();
    final fallbackImages = data['p_images'] as List? ?? [];
    final rawColorImages = data['p_color_images'] as Map? ?? {};

    selectedColors.clear();
    colorImagesMap.clear();

    if (rawColors.isEmpty) {
      final defaultColor = colorUtil.first.toARGB32();
      selectedColors.add(defaultColor);
      colorImagesMap[defaultColor] = List<dynamic>.generate(
        3,
        (i) => i < fallbackImages.length ? fallbackImages[i].toString() : null,
      );
      activeColor.value = defaultColor;
    } else {
      for (int idx = 0; idx < rawColors.length; idx++) {
        final cVal = rawColors[idx];
        selectedColors.add(cVal);
        final perColor = rawColorImages[cVal.toString()] as List?;
        final imgs = perColor ?? (idx == 0 ? fallbackImages : const []);
        colorImagesMap[cVal] = List<dynamic>.generate(
          3,
          (i) => i < imgs.length ? imgs[i].toString() : null,
        );
      }
      activeColor.value = selectedColors.first;
    }
    colorImagesMap.refresh();
  }

  Future<void> pickImage(int index, BuildContext context) async {
    try {
      final img = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 35,
        maxWidth: 800,
        maxHeight: 800,
      );
      if (img != null) {
        final list =
            List<dynamic>.from(colorImagesMap[activeColor.value] ?? [null, null, null]);
        list[index] = File(img.path);
        colorImagesMap[activeColor.value] = list;
        colorImagesMap.refresh();
      }
    } catch (e) {
      if (context.mounted) {
        VxToast.show(context, msg: e.toString());
      }
    }
  }

  void removeImageAt(int index) {
    final list =
        List<dynamic>.from(colorImagesMap[activeColor.value] ?? [null, null, null]);
    list[index] = null;
    colorImagesMap[activeColor.value] = list;
    colorImagesMap.refresh();
  }

  Future<void> uploadImage() async {
    pImagesLinks.clear();
    pColorImagesLinks.clear();

    for (final cVal in selectedColors) {
      final slots = colorImagesMap[cVal] ?? [];
      final encodedForColor = <String>[];
      for (final item in slots) {
        if (item is File) {
          final bytes = await item.readAsBytes();
          final uri = 'data:image/jpeg;base64,${base64Encode(bytes)}';
          encodedForColor.add(uri);
          pImagesLinks.add(uri);
        } else if (item is String && item.isNotEmpty) {
          encodedForColor.add(item);
          pImagesLinks.add(item);
        }
      }
      pColorImagesLinks[cVal.toString()] = encodedForColor;
    }
  }

  Future<void> uploadProduct(BuildContext context) async {
    final hc = Get.isRegistered<HomeController>()
        ? Get.find<HomeController>()
        : null;
    final sellerName = (hc != null && hc.shopName.value.isNotEmpty)
        ? hc.shopName.value
        : (hc != null && hc.userName.value.isNotEmpty
            ? hc.userName.value
            : (auth.currentUser?.email?.split('@').first ?? 'Seller'));

    final store = firestore.collection(productCollection).doc();
    await store.set({
      'is_featured': false,
      'p_categories': categoryValue.value,
      'p_subcategories': subcategoryValue.value,
      'p_color': selectedColors.toList(),
      'p_color_images': pColorImagesLinks,
      'p_images': pImagesLinks,
      'p_wishlist': [],
      'p_description': pDescController.text.trim(),
      'p_name': pNameController.text.trim(),
      'p_prices': pPriceController.text.trim(),
      'p_quentity': pQuentityController.text.trim(),
      'p_seller': sellerName,
      'p_rating': '5.0',
      'vendor_id': currentUid,
      'featured_id': ''
    });
    isloading(false);
    if (context.mounted) {
      VxToast.show(context, msg: "Product Uploaded");
    }
  }

  Future<void> updateProduct(String docId, BuildContext context) async {
    await firestore.collection(productCollection).doc(docId).update({
      'p_categories': categoryValue.value,
      'p_subcategories': subcategoryValue.value,
      'p_color': selectedColors.toList(),
      'p_color_images': pColorImagesLinks,
      'p_images': pImagesLinks,
      'p_description': pDescController.text.trim(),
      'p_name': pNameController.text.trim(),
      'p_prices': pPriceController.text.trim(),
      'p_quentity': pQuentityController.text.trim(),
    });
    isloading(false);
    if (context.mounted) {
      VxToast.show(context, msg: "Product Updated");
    }
  }

  Future<void> addfeatured(String docId) async {
    await firestore.collection(productCollection).doc(docId).set(
        {'featured_id': currentUid, 'is_featured': true},
        SetOptions(merge: true));
  }

  Future<void> removefeatured(String docId) async {
    await firestore.collection(productCollection).doc(docId).set(
        {'featured_id': '', 'is_featured': false}, SetOptions(merge: true));
  }

  Future<void> removeProduct(String docId) async {
    await firestore.collection(productCollection).doc(docId).delete();
  }
}
