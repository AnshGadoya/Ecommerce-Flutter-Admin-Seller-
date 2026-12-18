import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/controller/profile_controller.dart';
import 'package:emart_seller/views/widget/common_textfield.dart';
import 'package:emart_seller/views/widget/loading_indicator.dart';
import 'package:emart_seller/views/widget/ourButton.dart';
import 'package:get/get.dart';

class ShopSetting extends StatelessWidget {
  const ShopSetting({super.key});

  @override
  Widget build(BuildContext context) {
    final profileController = Get.find<ProfileController>();

    return Obx(
      () => Scaffold(
        backgroundColor: scaffoldBg,
        appBar: AppBar(
          leading: const BackButton(color: slateText),
          title: const Text(
            shopSetting,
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
            child: profileController.isLoading.value
                ? SizedBox(height: 48, child: loadingIndicator())
                : commonButton(
                    title: 'Save Shop Info',
                    onPress: () async {
                      FocusScope.of(context).unfocus();
                      profileController.isLoading(true);
                      await profileController.updateShop(
                        shopName: profileController.shopNameController.text,
                        shopAdd: profileController.shopAdressController.text,
                        shopMobile: profileController.shopMobileController.text,
                        shopWebsite:
                            profileController.shopWebsiteController.text,
                        shopDesc: profileController.shopDescController.text,
                      );
                      if (context.mounted) {
                        VxToast.show(context, msg: "Shop Updated");
                        Get.back();
                      }
                    },
                  ),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: cardBorder),
            ),
            child: Column(
              children: [
                customTextField(
                  label: shopName,
                  hint: nameHint,
                  controller: profileController.shopNameController,
                ),
                const SizedBox(height: 14),
                customTextField(
                  label: 'Shop Address',
                  hint: shopAddressHint,
                  controller: profileController.shopAdressController,
                ),
                const SizedBox(height: 14),
                customTextField(
                  label: mobile,
                  hint: shopMobileHint,
                  keyboardType: TextInputType.phone,
                  controller: profileController.shopMobileController,
                ),
                const SizedBox(height: 14),
                customTextField(
                  label: website,
                  hint: shopWebsiteHint,
                  keyboardType: TextInputType.url,
                  controller: profileController.shopWebsiteController,
                ),
                const SizedBox(height: 14),
                customTextField(
                  label: description,
                  hint: shopDescHint,
                  isdesc: true,
                  controller: profileController.shopDescController,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
