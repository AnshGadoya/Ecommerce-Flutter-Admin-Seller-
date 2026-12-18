import 'package:emart_seller/const/firebase_const.dart';
import 'package:get/get.dart';

class HomeController extends GetxController {
  var navIndex = 0.obs;
  var userName = ''.obs;
  var shopName = ''.obs;

  @override
  void onInit() {
    super.onInit();
    getUserName();
  }

  Future<void> getUserName() async {
    final uid = currentUid;
    if (uid.isEmpty) return;

    try {
      final doc = await firestore.collection(vendorController).doc(uid).get();
      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        userName.value = (data['vendor_name'] ?? '').toString();
        shopName.value = (data['shop_name'] ?? '').toString();
        return;
      }

      final query = await firestore
          .collection(vendorController)
          .where('id', isEqualTo: uid)
          .limit(1)
          .get();
      if (query.docs.isNotEmpty) {
        final data = query.docs.first.data();
        userName.value = (data['vendor_name'] ?? '').toString();
        shopName.value = (data['shop_name'] ?? '').toString();
        return;
      }
    } catch (_) {}

    if (userName.value.isEmpty) {
      userName.value = auth.currentUser?.email?.split('@').first ?? 'Seller';
    }
  }
}
