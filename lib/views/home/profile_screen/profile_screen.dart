import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/controller/auth_controller/auth_controller.dart';
import 'package:emart_seller/controller/profile_controller.dart';
import 'package:emart_seller/services/store_services.dart';
import 'package:emart_seller/views/auth_screen/login_screen.dart';
import 'package:emart_seller/views/home/profile_screen/edit_profle_screen.dart';
import 'package:emart_seller/views/home/profile_screen/message/message_screen.dart';
import 'package:emart_seller/views/home/profile_screen/shop_setting.dart';
import 'package:emart_seller/views/widget/app_network_image.dart';
import 'package:emart_seller/views/widget/appbar_widget.dart';
import 'package:emart_seller/views/widget/loading_indicator.dart';
import 'package:get/get.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Logout',
          style: TextStyle(fontWeight: FontWeight.w700, color: slateText),
        ),
        content: const Text(
          'Are you sure you want to sign out of your seller account?',
          style: TextStyle(color: mutedText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: red,
              foregroundColor: white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      final authCtrl = Get.isRegistered<AuthController>()
          ? Get.find<AuthController>()
          : Get.put(AuthController());
      await authCtrl.signoutMethod(context);
      Get.offAll(() => const LoginScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProfileController());
    final uid = currentUid;

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: appBarWidget(
        title: setting,
        actions: [
          IconButton(
            tooltip: logout,
            onPressed: () => _confirmLogout(context),
            icon: const Icon(Icons.logout_rounded, color: red),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: uid.isEmpty
          ? const Center(child: Text('Please sign in'))
          : StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: StoreServices.streamVendor(uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return loadingIndicator();
                }

                final data = snapshot.data?.data() ?? <String, dynamic>{};
                controller.populateFromMap(data);

                final vendorName =
                    (data['vendor_name'] ?? '').toString().isNotEmpty
                        ? data['vendor_name'].toString()
                        : (auth.currentUser?.email?.split('@').first ??
                            'Seller');
                final emailAddr = (data['email'] ?? '').toString().isNotEmpty
                    ? data['email'].toString()
                    : (auth.currentUser?.email ?? '');
                final shopNameStr = (data['shop_name'] ?? '').toString();
                final imageUrl = (data['imageUrl'] ?? '').toString();

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Profile Header Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: cardBorder),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(36),
                            child: imageUrl.isEmpty
                                ? Container(
                                    width: 68,
                                    height: 68,
                                    color: indigoSoft,
                                    child: const Icon(
                                      Icons.storefront_rounded,
                                      color: indigoAccent,
                                      size: 32,
                                    ),
                                  )
                                : appNetworkImage(
                                    imageUrl,
                                    width: 68,
                                    height: 68,
                                    fit: BoxFit.cover,
                                  ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  vendorName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: slateText,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                if (emailAddr.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    emailAddr,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: mutedText,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                                if (shopNameStr.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: indigoSoft,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      shopNameStr,
                                      style: const TextStyle(
                                        color: indigoAccent,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: editProfile,
                            onPressed: () => Get.to(
                              () => EditProfileScreen(username: vendorName),
                            ),
                            icon: const Icon(Icons.edit_outlined,
                                color: indigoAccent),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Menu Options
                    _SettingsTile(
                      icon: Icons.person_outline_rounded,
                      iconColor: indigoAccent,
                      iconBg: indigoSoft,
                      title: editProfile,
                      subtitle: 'Update your name, avatar, and password',
                      onTap: () => Get.to(
                        () => EditProfileScreen(username: vendorName),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _SettingsTile(
                      icon: Icons.storefront_outlined,
                      iconColor: green,
                      iconBg: emeraldSoft,
                      title: shopSetting,
                      subtitle: 'Manage shop name, address, mobile & website',
                      onTap: () => Get.to(() => const ShopSetting()),
                    ),
                    const SizedBox(height: 10),
                    _SettingsTile(
                      icon: Icons.chat_bubble_outline_rounded,
                      iconColor: skyColor,
                      iconBg: skySoft,
                      title: 'Customer Messages',
                      subtitle: 'Reply to buyer inquiries in real time',
                      onTap: () => Get.to(() => const MessageScreen()),
                    ),
                    const SizedBox(height: 10),
                    _SettingsTile(
                      icon: Icons.logout_rounded,
                      iconColor: red,
                      iconBg: roseSoft,
                      title: logout,
                      subtitle: 'Sign out of this seller device',
                      onTap: () => _confirmLogout(context),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        onTap: onTap,
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor, size: 22),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: slateText,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: mutedText, fontSize: 12),
        ),
        trailing:
            const Icon(Icons.chevron_right_rounded, color: mutedText),
      ),
    );
  }
}
