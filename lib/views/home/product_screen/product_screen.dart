import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/controller/product_controller.dart';
import 'package:emart_seller/services/store_services.dart';
import 'package:emart_seller/views/home/product_screen/add_product.dart';
import 'package:emart_seller/views/home/product_screen/product_detail.dart';
import 'package:emart_seller/views/widget/app_network_image.dart';
import 'package:emart_seller/views/widget/appbar_widget.dart';
import 'package:emart_seller/views/widget/loading_indicator.dart';
import 'package:get/get.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  final ProductController controller = Get.put(ProductController());
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';
  String _filter = 'All'; // All, Featured, Low Stock

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete(String docId, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Product',
          style: TextStyle(fontWeight: FontWeight.w700, color: slateText),
        ),
        content: Text(
          'Are you sure you want to delete "$name"? This cannot be undone.',
          style: const TextStyle(color: mutedText),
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
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await controller.removeProduct(docId);
      if (mounted) VxToast.show(context, msg: "Product Removed");
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = currentUid;

    return Scaffold(
      backgroundColor: scaffoldBg,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 72),
        child: FloatingActionButton.extended(
          backgroundColor: indigoAccent,
          foregroundColor: white,
          onPressed: () async {
            controller.resetForm();
            await controller.getCategories();
            controller.popularCategories();
            Get.to(() => const AddProduct());
          },
          icon: const Icon(Icons.add),
          label: const Text(
            'Add Product',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ),
      appBar: appBarWidget(title: product),
      body: uid.isEmpty
          ? const Center(child: Text('Please sign in to manage products'))
          : Column(
              children: [
                // Search & Filter Bar
                Container(
                  color: cardBg,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Column(
                    children: [
                      TextField(
                        controller: _searchCtrl,
                        onChanged: (v) =>
                            setState(() => _searchQuery = v.trim().toLowerCase()),
                        decoration: InputDecoration(
                          hintText: 'Search products...',
                          hintStyle: const TextStyle(color: mutedText),
                          prefixIcon:
                              const Icon(Icons.search, color: mutedText),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 18),
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: scaffoldBg,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: cardBorder),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: cardBorder),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: ['All', 'Featured', 'Low Stock'].map((f) {
                          final selected = _filter == f;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(f),
                              selected: selected,
                              selectedColor: indigoSoft,
                              labelStyle: TextStyle(
                                color: selected ? indigoAccent : mutedText,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                              side: BorderSide(
                                color: selected ? indigoAccent : cardBorder,
                              ),
                              onSelected: (_) => setState(() => _filter = f),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: cardBorder),
                Expanded(
                  child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: StoreServices.getProduct(uid),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return loadingIndicator();
                      }
                      final allDocs = snapshot.data!.docs;
                      final filtered = allDocs.where((doc) {
                        final data = doc.data();
                        final name =
                            (data['p_name'] ?? '').toString().toLowerCase();
                        final cat = (data['p_categories'] ?? '')
                            .toString()
                            .toLowerCase();
                        if (_searchQuery.isNotEmpty &&
                            !name.contains(_searchQuery) &&
                            !cat.contains(_searchQuery)) {
                          return false;
                        }
                        if (_filter == 'Featured' &&
                            data['is_featured'] != true) {
                          return false;
                        }
                        if (_filter == 'Low Stock') {
                          final qty =
                              int.tryParse((data['p_quentity'] ?? '0').toString()) ??
                                  0;
                          if (qty > 5) return false;
                        }
                        return true;
                      }).toList();

                      if (filtered.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.inventory_2_outlined,
                                  size: 48, color: mutedText),
                              const SizedBox(height: 10),
                              Text(
                                allDocs.isEmpty
                                    ? 'No products yet'
                                    : 'No matching products',
                                style: const TextStyle(
                                  color: slateText,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Tap "Add Product" to create a listing.',
                                style: TextStyle(color: mutedText, fontSize: 13),
                              ),
                            ],
                          ),
                        );
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 150),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final doc = filtered[index];
                          final data = doc.data();
                          final images = data['p_images'] as List? ?? [];
                          final isFeatured = data['is_featured'] == true;
                          final qty =
                              int.tryParse((data['p_quentity'] ?? '0').toString()) ??
                                  0;
                          final lowStock = qty <= 5;

                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: cardBorder),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => Get.to(
                                () => ProductDetail(data: doc),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: appNetworkImage(
                                        images.isNotEmpty
                                            ? images.first.toString()
                                            : '',
                                        width: 68,
                                        height: 68,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            (data['p_name'] ?? '').toString(),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: slateText,
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            (data['p_categories'] ?? '')
                                                .toString(),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: mutedText,
                                              fontSize: 12,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Wrap(
                                            spacing: 8,
                                            runSpacing: 4,
                                            crossAxisAlignment:
                                                WrapCrossAlignment.center,
                                            children: [
                                              Text(
                                                'Rs.${data['p_prices'] ?? '0'}',
                                                style: const TextStyle(
                                                  color: indigoAccent,
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 14,
                                                ),
                                              ),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 7,
                                                        vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: lowStock
                                                      ? roseSoft
                                                      : lightGrey,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  'Qty: $qty',
                                                  style: TextStyle(
                                                    color: lowStock
                                                        ? red
                                                        : mutedText,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                              if (isFeatured)
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 7,
                                                      vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: emeraldSoft,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                  ),
                                                  child: const Text(
                                                    'Featured',
                                                    style: TextStyle(
                                                      color: green,
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    PopupMenuButton<String>(
                                      icon: const Icon(Icons.more_vert,
                                          color: mutedText),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      onSelected: (value) async {
                                        if (value == 'featured') {
                                          if (isFeatured) {
                                            await controller
                                                .removefeatured(doc.id);
                                            if (context.mounted) {
                                              VxToast.show(context,
                                                  msg: "Removed from Featured");
                                            }
                                          } else {
                                            await controller
                                                .addfeatured(doc.id);
                                            if (context.mounted) {
                                              VxToast.show(context,
                                                  msg: "Marked as Featured");
                                            }
                                          }
                                        } else if (value == 'edit') {
                                          Get.to(() =>
                                              AddProduct(productDoc: doc));
                                        } else if (value == 'delete') {
                                          await _confirmDelete(
                                            doc.id,
                                            (data['p_name'] ?? 'product')
                                                .toString(),
                                          );
                                        }
                                      },
                                      itemBuilder: (context) => [
                                        PopupMenuItem(
                                          value: 'featured',
                                          child: Row(
                                            children: [
                                              Icon(
                                                isFeatured
                                                    ? Icons.star
                                                    : Icons.star_border,
                                                color: isFeatured
                                                    ? green
                                                    : mutedText,
                                                size: 20,
                                              ),
                                              const SizedBox(width: 10),
                                              Text(isFeatured
                                                  ? 'Remove Featured'
                                                  : 'Mark Featured'),
                                            ],
                                          ),
                                        ),
                                        const PopupMenuItem(
                                          value: 'edit',
                                          child: Row(
                                            children: [
                                              Icon(Icons.edit_outlined,
                                                  color: indigoAccent,
                                                  size: 20),
                                              SizedBox(width: 10),
                                              Text('Edit Product'),
                                            ],
                                          ),
                                        ),
                                        const PopupMenuItem(
                                          value: 'delete',
                                          child: Row(
                                            children: [
                                              Icon(Icons.delete_outline,
                                                  color: red, size: 20),
                                              SizedBox(width: 10),
                                              Text('Delete',
                                                  style: TextStyle(color: red)),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
