import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emart_seller/const/const.dart';
import 'package:get/get.dart';

class OrderController extends GetxController {
  var orders = <Map<String, dynamic>>[].obs;

  var confirm = false.obs;
  var ondelivery = false.obs;
  var delivery = false.obs;

  void getOrders(dynamic data) {
    orders.clear();
    final uid = currentUid;
    final rawOrders = data['orders'];
    if (rawOrders is! List) return;
    for (final item in rawOrders) {
      if (item is Map && item['vendor_id'] == uid) {
        orders.add(Map<String, dynamic>.from(item));
      }
    }
  }

  Future<void> changeStatus({
    required String title,
    required bool status,
    required String docId,
  }) async {
    final store = firestore.collection(orderCollection).doc(docId);
    await store.set({title: status}, SetOptions(merge: true));
  }
}
