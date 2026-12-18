import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/controller/home_controller.dart';
import 'package:emart_seller/controller/product_controller.dart';
import 'package:emart_seller/services/store_services.dart';
import 'package:emart_seller/views/home/product_screen/add_product.dart';
import 'package:emart_seller/views/home/product_screen/product_detail.dart';
import 'package:emart_seller/views/home/profile_screen/message/message_screen.dart';
import 'package:emart_seller/views/home/profile_screen/shop_setting.dart';
import 'package:emart_seller/views/widget/app_network_image.dart';
import 'package:emart_seller/views/widget/appbar_widget.dart';
import 'package:emart_seller/views/widget/dashboard_button.dart';
import 'package:emart_seller/views/widget/loading_indicator.dart';
import 'package:get/get.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final homeController = Get.find<HomeController>();
    final uid = currentUid;

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: appBarWidget(title: 'Dashboard'),
      body: uid.isEmpty
          ? const Center(
              child: Text('Please sign in to view your dashboard'),
            )
          : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: StoreServices.getProduct(uid),
              builder: (context, productSnapshot) {
                if (!productSnapshot.hasData) {
                  return loadingIndicator();
                }

                final products =
                    List<QueryDocumentSnapshot<Map<String, dynamic>>>.from(
                        productSnapshot.data!.docs);

                products.sort((a, b) {
                  final aLen = (a.data()['p_wishlist'] as List?)?.length ?? 0;
                  final bLen = (b.data()['p_wishlist'] as List?)?.length ?? 0;
                  return bLen.compareTo(aLen);
                });

                // Compute average rating across products
                double ratingSum = 0;
                int ratingCount = 0;
                for (final doc in products) {
                  final r = double.tryParse(
                      (doc.data()['p_rating'] ?? '').toString());
                  if (r != null) {
                    ratingSum += r;
                    ratingCount++;
                  }
                }
                final avgRating = ratingCount > 0
                    ? (ratingSum / ratingCount).toStringAsFixed(1)
                    : '5.0';

                return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: StoreServices.getOrder(uid),
                  builder: (context, orderSnapshot) {
                    final orderDocs = orderSnapshot.data?.docs ?? [];
                    double totalRevenue = 0;
                    for (final orderDoc in orderDocs) {
                      final orderItems = orderDoc.data()['orders'];
                      if (orderItems is List) {
                        for (final item in orderItems) {
                          if (item is Map && item['vendor_id'] == uid) {
                            totalRevenue += double.tryParse(
                                    (item['tprice'] ?? '0').toString()) ??
                                0;
                          }
                        }
                      }
                    }

                    return RefreshIndicator(
                      onRefresh: () => homeController.getUserName(),
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 104),
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          // Greeting Banner
                          Obx(
                            () {
                              final displayName =
                                  homeController.shopName.value.isNotEmpty
                                      ? homeController.shopName.value
                                      : (homeController
                                              .userName.value.isNotEmpty
                                          ? homeController.userName.value
                                          : 'Seller');
                              return Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [purpleColor, indigoAccent],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'STORE OVERVIEW',
                                            style: TextStyle(
                                              color: Colors.white70,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 1.1,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Hello, $displayName',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: white,
                                              fontSize: 19,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${products.length} active products • ${orderDocs.length} orders',
                                            style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: white,
                                        foregroundColor: indigoAccent,
                                        elevation: 0,
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 10),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                      onPressed: () async {
                                        final pc = Get.put(ProductController());
                                        pc.resetForm();
                                        await pc.getCategories();
                                        pc.popularCategories();
                                        Get.to(() => const AddProduct());
                                      },
                                      icon: const Icon(Icons.add, size: 18),
                                      label: const Text(
                                        'Add',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w700),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 14),

                          // 2x2 KPI Grid (compact fixed-height rows, no extra GridView gap)
                          Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 82,
                                  child: dashBoardButton(
                                    context,
                                    title: product,
                                    count: '${products.length}',
                                    iconData: Icons.inventory_2_rounded,
                                    accentColor: indigoAccent,
                                    softBg: indigoSoft,
                                    onTap: () =>
                                        homeController.navIndex.value = 1,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: SizedBox(
                                  height: 82,
                                  child: dashBoardButton(
                                    context,
                                    title: orders,
                                    count: '${orderDocs.length}',
                                    iconData: Icons.receipt_long_rounded,
                                    accentColor: skyColor,
                                    softBg: skySoft,
                                    onTap: () =>
                                        homeController.navIndex.value = 2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 82,
                                  child: dashBoardButton(
                                    context,
                                    title: rating,
                                    count: avgRating,
                                    iconData: Icons.star_rounded,
                                    accentColor: amberColor,
                                    softBg: amberSoft,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: SizedBox(
                                  height: 82,
                                  child: dashBoardButton(
                                    context,
                                    title: 'Revenue',
                                    count:
                                        'Rs.${totalRevenue.toStringAsFixed(0)}',
                                    iconData: Icons.payments_rounded,
                                    accentColor: green,
                                    softBg: emeraldSoft,
                                    onTap: () =>
                                        homeController.navIndex.value = 2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Divider(height: 1, color: cardBorder),
                          ),

                          // Quick Actions
                          const Text(
                            'Quick Actions',
                            style: TextStyle(
                              color: slateText,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              _QuickActionChip(
                                icon: Icons.add_box_outlined,
                                label: 'New Product',
                                onTap: () async {
                                  final pc = Get.put(ProductController());
                                  pc.resetForm();
                                  await pc.getCategories();
                                  pc.popularCategories();
                                  Get.to(() => const AddProduct());
                                },
                              ),
                              const SizedBox(width: 8),
                              _QuickActionChip(
                                icon: Icons.chat_bubble_outline_rounded,
                                label: 'Messages',
                                onTap: () => Get.to(() => const MessageScreen()),
                              ),
                              const SizedBox(width: 8),
                              _QuickActionChip(
                                icon: Icons.storefront_outlined,
                                label: 'Shop Info',
                                onTap: () => Get.to(() => const ShopSetting()),
                              ),
                            ],
                          ),
                          const Padding(
                            padding: EdgeInsets.only(top: 16, bottom: 8),
                            child: Divider(height: 1, color: cardBorder),
                          ),

                          // Popular Products
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                popular,
                                style: TextStyle(
                                  color: slateText,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              TextButton(
                                onPressed: () =>
                                    homeController.navIndex.value = 1,
                                child: const Text(
                                  'See All',
                                  style: TextStyle(
                                    color: indigoAccent,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          if (products.isEmpty)
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: cardBg,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: cardBorder),
                              ),
                              child: const Column(
                                children: [
                                  Icon(Icons.inventory_2_outlined,
                                      size: 40, color: mutedText),
                                  SizedBox(height: 8),
                                  Text(
                                    'No products yet',
                                    style: TextStyle(
                                      color: slateText,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Tap Add to publish your first product.',
                                    style: TextStyle(
                                        color: mutedText, fontSize: 12),
                                  ),
                                ],
                              ),
                            )
                          else
                            ...products.take(6).map((doc) {
                              final data = doc.data();
                              final images = data['p_images'] as List? ?? [];
                              final wishlistCount =
                                  (data['p_wishlist'] as List?)?.length ?? 0;
                              final qty = (data['p_quentity'] ?? '0').toString();
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Material(
                                  color: cardBg,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    side: const BorderSide(color: cardBorder),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 6),
                                    onTap: () => Get.to(
                                      () => ProductDetail(data: doc),
                                    ),
                                    leading: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: appNetworkImage(
                                        images.isNotEmpty
                                            ? images.first.toString()
                                            : '',
                                        width: 56,
                                        height: 56,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    title: Text(
                                      (data['p_name'] ?? '').toString(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: slateText,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
                                    ),
                                    subtitle: Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              'Rs.${data['p_prices'] ?? '0'}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: indigoAccent,
                                                fontWeight: FontWeight.w700,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Text(
                                            'Stock: $qty',
                                            style: const TextStyle(
                                              color: mutedText,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    trailing: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: roseSoft,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.favorite,
                                              color: red, size: 14),
                                          const SizedBox(width: 4),
                                          Text(
                                            '$wishlistCount',
                                            style: const TextStyle(
                                              color: red,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: cardBorder),
          ),
          child: Column(
            children: [
              Icon(icon, color: indigoAccent, size: 22),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: slateText,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
