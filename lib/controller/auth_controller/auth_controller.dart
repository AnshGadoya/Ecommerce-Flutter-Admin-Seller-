import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emart_seller/const/const.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class AuthController extends GetxController {
  var isLoading = false.obs;
  var obscurePassword = true.obs;
  var obscureConfirmPassword = true.obs;

  final passController = TextEditingController();
  final emailController = TextEditingController(text: 'vn@gmail.com');

  Future<bool> _isVendorAccount(String uid) async {
    final doc = await firestore.collection(vendorController).doc(uid).get();
    if (doc.exists) return true;
    final query = await firestore
        .collection(vendorController)
        .where('id', isEqualTo: uid)
        .limit(1)
        .get();
    return query.docs.isNotEmpty;
  }

  Future<UserCredential?> loginMethod({required BuildContext context}) async {
    UserCredential? userCredential;
    try {
      userCredential = await auth.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passController.text,
      );
      final user = userCredential.user;
      if (user != null) {
        final isVendor = await _isVendorAccount(user.uid);
        if (!isVendor) {
          final customerDoc =
              await firestore.collection('users').doc(user.uid).get();
          await auth.signOut();
          if (context.mounted) {
            VxToast.show(
              context,
              msg: customerDoc.exists
                  ? 'Customer accounts cannot log in to the Seller app.'
                  : 'Access denied: This account is not registered as a Seller.',
            );
          }
          return null;
        }
      }
    } on FirebaseAuthException catch (e) {
      if (context.mounted) {
        VxToast.show(context, msg: e.message ?? 'Invalid email or password');
      }
    } catch (e) {
      if (context.mounted) {
        VxToast.show(context, msg: e.toString());
      }
    }
    return userCredential;
  }

  Future<UserCredential?> signupMethod({
    required String name,
    required String shopName,
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    UserCredential? userCredential;
    try {
      userCredential = await auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = userCredential.user;
      if (user != null) {
        await firestore.collection(vendorController).doc(user.uid).set({
          'id': user.uid,
          'role': 'vendor',
          'vendor_name': name.trim(),
          'shop_name': shopName.trim(),
          'email': email.trim(),
          'imageUrl': '',
          'shopadd': '',
          'shopmobile': '',
          'shopwebsite': '',
          'shopDesc': '',
          'created_at': FieldValue.serverTimestamp(),
        });
      }
    } on FirebaseAuthException catch (e) {
      if (context.mounted) {
        VxToast.show(context, msg: e.message ?? 'Could not create account');
      }
    } catch (e) {
      if (context.mounted) {
        VxToast.show(context, msg: e.toString());
      }
    }
    return userCredential;
  }

  Future<bool> resetPassword(String email, BuildContext context) async {
    try {
      await auth.sendPasswordResetEmail(email: email.trim());
      if (context.mounted) {
        VxToast.show(context, msg: 'Password reset email sent');
      }
      return true;
    } on FirebaseAuthException catch (e) {
      if (context.mounted) {
        VxToast.show(context, msg: e.message ?? 'Could not send reset email');
      }
      return false;
    }
  }

  Future<void> signoutMethod(BuildContext context) async {
    try {
      await auth.signOut();
      emailController.text = 'vn@gmail.com';
      passController.clear();
    } catch (e) {
      if (context.mounted) {
        VxToast.show(context, msg: e.toString());
      }
    }
  }
}
