import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/controller/home_controller.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class ProfileController extends GetxController {
  Map<String, dynamic> vendorData = {};
  var profileImg = ''.obs;
  var profileImgLink = '';
  var isLoading = false.obs;

  final nameController = TextEditingController();
  final oldpassController = TextEditingController();
  final newpassController = TextEditingController();

  // Shop controllers
  final shopNameController = TextEditingController();
  final shopAdressController = TextEditingController();
  final shopMobileController = TextEditingController();
  final shopWebsiteController = TextEditingController();
  final shopDescController = TextEditingController();

  void populateFromMap(Map<String, dynamic> data) {
    vendorData = data;
    nameController.text = (data['vendor_name'] ?? '').toString();
    profileImgLink = (data['imageUrl'] ?? '').toString();
    shopNameController.text = (data['shop_name'] ?? '').toString();
    shopAdressController.text = (data['shopadd'] ?? '').toString();
    shopMobileController.text = (data['shopmobile'] ?? '').toString();
    shopWebsiteController.text = (data['shopwebsite'] ?? '').toString();
    shopDescController.text = (data['shopDesc'] ?? '').toString();
  }

  Future<void> changeImage(BuildContext context) async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 40,
        maxWidth: 400,
        maxHeight: 400,
      );
      if (image == null) return;
      profileImg.value = image.path;
    } on PlatformException catch (e) {
      if (context.mounted) {
        VxToast.show(context, msg: e.toString());
      }
    }
  }

  Future<void> uploadImage() async {
    if (profileImg.value.isEmpty) return;
    final bytes = await File(profileImg.value).readAsBytes();
    profileImgLink = 'data:image/jpeg;base64,${base64Encode(bytes)}';
  }

  Future<void> updateProfile({
    required String name,
    String? password,
    required String imgUrl,
  }) async {
    final uid = currentUid;
    if (uid.isEmpty) {
      isLoading(false);
      return;
    }
    final payload = <String, dynamic>{
      'id': uid,
      'vendor_name': name.trim(),
      'imageUrl': imgUrl,
      if (auth.currentUser?.email != null) 'email': auth.currentUser!.email,
    };
    if (password != null && password.isNotEmpty) {
      payload['password'] = password;
    }
    await firestore
        .collection(vendorController)
        .doc(uid)
        .set(payload, SetOptions(merge: true));

    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().userName.value = name.trim();
    }
    profileImg.value = '';
    isLoading(false);
  }

  Future<bool> changeAuthPass({
    required String email,
    required String password,
    required String newPassword,
  }) async {
    try {
      final user = currentUser;
      if (user == null) return false;
      final cred =
          EmailAuthProvider.credential(email: email, password: password);
      await user.reauthenticateWithCredential(cred);
      await user.updatePassword(newPassword);
      return true;
    } catch (e) {
      log(e.toString());
      return false;
    }
  }

  Future<void> updateShop({
    required String shopName,
    required String shopAdd,
    required String shopMobile,
    required String shopWebsite,
    required String shopDesc,
  }) async {
    final uid = currentUid;
    if (uid.isEmpty) {
      isLoading(false);
      return;
    }
    await firestore.collection(vendorController).doc(uid).set({
      'id': uid,
      'shop_name': shopName.trim(),
      'shopadd': shopAdd.trim(),
      'shopmobile': shopMobile.trim(),
      'shopwebsite': shopWebsite.trim(),
      'shopDesc': shopDesc.trim(),
    }, SetOptions(merge: true));

    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().shopName.value = shopName.trim();
    }

    if (shopName.trim().isNotEmpty) {
      final prods = await firestore
          .collection(productCollection)
          .where('vendor_id', isEqualTo: uid)
          .get();
      if (prods.docs.isNotEmpty) {
        final batch = firestore.batch();
        for (final doc in prods.docs) {
          batch.update(doc.reference, {'p_seller': shopName.trim()});
        }
        await batch.commit();
      }
    }
    isLoading(false);
  }
}
