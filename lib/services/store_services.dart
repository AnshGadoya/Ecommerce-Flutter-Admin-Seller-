import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emart_seller/const/const.dart';

class StoreServices {
  static Future<QuerySnapshot<Map<String, dynamic>>> getProfile(String uid) {
    return firestore
        .collection(vendorController)
        .where('id', isEqualTo: uid)
        .get();
  }

  static Stream<DocumentSnapshot<Map<String, dynamic>>> streamVendor(
      String uid) {
    return firestore.collection(vendorController).doc(uid).snapshots();
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> getMessage(String uid) {
    return firestore
        .collection(chatsCollection)
        .where('users.$uid', isEqualTo: null)
        .snapshots();
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> getOrder(String uid) {
    return firestore
        .collection(orderCollection)
        .where('vendors', arrayContains: uid)
        .snapshots();
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> getProduct(String uid) {
    return firestore
        .collection(productCollection)
        .where('vendor_id', isEqualTo: uid)
        .snapshots();
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> getUserMessage(
      String docId) {
    return firestore
        .collection(chatsCollection)
        .doc(docId)
        .collection(messagesCollection)
        .orderBy('created_on', descending: false)
        .snapshots();
  }
}
