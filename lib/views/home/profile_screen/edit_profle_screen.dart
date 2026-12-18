import 'dart:io';

import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/controller/profile_controller.dart';
import 'package:emart_seller/views/widget/app_network_image.dart';
import 'package:emart_seller/views/widget/common_textfield.dart';
import 'package:emart_seller/views/widget/loading_indicator.dart';
import 'package:emart_seller/views/widget/ourButton.dart';
import 'package:get/get.dart';

class EditProfileScreen extends StatefulWidget {
  final String? username;
  const EditProfileScreen({super.key, this.username});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final ProfileController profilecontroller = Get.find<ProfileController>();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    profilecontroller.nameController.text =
        widget.username ?? profilecontroller.nameController.text;
    profilecontroller.oldpassController.clear();
    profilecontroller.newpassController.clear();
  }

  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    profilecontroller.isLoading(true);

    try {
      if (profilecontroller.profileImg.value.isNotEmpty) {
        await profilecontroller.uploadImage();
      } else {
        profilecontroller.profileImgLink =
            (profilecontroller.vendorData['imageUrl'] ?? '').toString();
      }

      final oldPass = profilecontroller.oldpassController.text;
      final newPass = profilecontroller.newpassController.text;

      if (oldPass.isNotEmpty || newPass.isNotEmpty) {
        if (oldPass.isEmpty || newPass.length < 6) {
          profilecontroller.isLoading(false);
          if (mounted) {
            VxToast.show(context,
                msg: 'Enter current password and new password (6+ chars)');
          }
          return;
        }
        final emailAddr = (profilecontroller.vendorData['email'] ??
                auth.currentUser?.email ??
                '')
            .toString();
        final ok = await profilecontroller.changeAuthPass(
          email: emailAddr,
          password: oldPass,
          newPassword: newPass,
        );
        if (!ok) {
          profilecontroller.isLoading(false);
          if (mounted) {
            VxToast.show(context, msg: "Current password is incorrect");
          }
          return;
        }
        await profilecontroller.updateProfile(
          imgUrl: profilecontroller.profileImgLink,
          password: newPass,
          name: profilecontroller.nameController.text,
        );
      } else {
        await profilecontroller.updateProfile(
          imgUrl: profilecontroller.profileImgLink,
          name: profilecontroller.nameController.text,
        );
      }

      if (mounted) {
        VxToast.show(context, msg: "Profile Updated");
        Get.back();
      }
    } catch (e) {
      profilecontroller.isLoading(false);
      if (mounted) VxToast.show(context, msg: e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final existingImg =
        (profilecontroller.vendorData['imageUrl'] ?? '').toString();

    return Obx(
      () => Scaffold(
        backgroundColor: scaffoldBg,
        appBar: AppBar(
          leading: const BackButton(color: slateText),
          title: const Text(
            editProfile,
            style: TextStyle(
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
            child: profilecontroller.isLoading.value
                ? SizedBox(height: 48, child: loadingIndicator())
                : commonButton(
                    title: 'Save Changes',
                    onPress: _saveProfile,
                  ),
          ),
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: cardBorder),
                  ),
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(50),
                        child: profilecontroller.profileImg.value.isNotEmpty
                            ? Image.file(
                                File(profilecontroller.profileImg.value),
                                width: 96,
                                height: 96,
                                fit: BoxFit.cover,
                              )
                            : existingImg.isNotEmpty
                                ? appNetworkImage(
                                    existingImg,
                                    width: 96,
                                    height: 96,
                                    fit: BoxFit.cover,
                                  )
                                : Container(
                                    width: 96,
                                    height: 96,
                                    color: indigoSoft,
                                    child: const Icon(
                                      Icons.person_rounded,
                                      size: 46,
                                      color: indigoAccent,
                                    ),
                                  ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: indigoAccent,
                          side: const BorderSide(color: indigoAccent),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () =>
                            profilecontroller.changeImage(context),
                        icon: const Icon(Icons.photo_camera_outlined, size: 18),
                        label: const Text(changeImage),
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
                      customTextField(
                        label: 'Vendor Name',
                        hint: nameHint,
                        controller: profilecontroller.nameController,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Name is required'
                            : null,
                      ),
                      const Divider(height: 28),
                      const Text(
                        "Change Password (Optional)",
                        style: TextStyle(
                          color: slateText,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Leave blank to keep your current password",
                        style: TextStyle(color: mutedText, fontSize: 12),
                      ),
                      const SizedBox(height: 14),
                      customTextField(
                        label: 'Current Password',
                        hint: passHint,
                        ispass: true,
                        controller: profilecontroller.oldpassController,
                      ),
                      const SizedBox(height: 14),
                      customTextField(
                        label: 'New Password',
                        hint: passHint,
                        ispass: true,
                        controller: profilecontroller.newpassController,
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
