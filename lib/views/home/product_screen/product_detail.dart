import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/controller/product_controller.dart';
import 'package:emart_seller/views/home/product_screen/add_product.dart';
import 'package:emart_seller/views/widget/app_network_image.dart';
import 'package:get/get.dart';

class ProductDetail extends StatefulWidget {
  final dynamic data;
  const ProductDetail({super.key, required this.data});

  @override
  State<ProductDetail> createState() => _ProductDetailState();
}

class _ProductDetailState extends State<ProductDetail> {
  int _currentImage = 0;
  int _selectedColorIdx = 0;
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  List<dynamic> _imagesForColor(Map<String, dynamic> raw, List<int> colors) {
    final fallback = raw['p_images'] as List? ?? [];
    if (colors.isEmpty) return fallback;
    final selectedColor = colors[_selectedColorIdx % colors.length];
    final colorImagesMap = raw['p_color_images'];
    if (colorImagesMap is Map) {
      final list = colorImagesMap[selectedColor.toString()];
      if (list is List && list.isNotEmpty) {
        return list;
      }
    }
    return fallback;
  }

  @override
  Widget build(BuildContext context) {
    final raw = widget.data is DocumentSnapshot
        ? (widget.data as DocumentSnapshot).data() as Map<String, dynamic>? ??
            {}
        : (widget.data as Map<String, dynamic>? ?? {});
    final colors = (raw['p_color'] as List? ?? []).whereType<int>().toList();
    final images = _imagesForColor(raw, colors);
    final wishlistCount = (raw['p_wishlist'] as List?)?.length ?? 0;
    final rating = double.tryParse((raw['p_rating'] ?? '5.0').toString()) ?? 5.0;
    final isFeatured = raw['is_featured'] == true;

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        leading: const BackButton(color: slateText),
        title: Text(
          (raw['p_name'] ?? 'Product').toString(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: slateText,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          if (widget.data is DocumentSnapshot)
            IconButton(
              tooltip: 'Edit Product',
              icon: const Icon(Icons.edit_outlined, color: indigoAccent),
              onPressed: () {
                Get.put(ProductController());
                Get.to(() => AddProduct(productDoc: widget.data));
              },
            ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: cardBorder),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Carousel
            Container(
              color: cardBg,
              child: Column(
                children: [
                  SizedBox(
                    height: 300,
                    child: images.isEmpty
                        ? Center(
                            child: appNetworkImage('', height: 220),
                          )
                        : PageView.builder(
                            controller: _pageController,
                            itemCount: images.length,
                            onPageChanged: (idx) =>
                                setState(() => _currentImage = idx),
                            itemBuilder: (_, index) => appNetworkImage(
                              images[index].toString(),
                              width: double.infinity,
                              height: 300,
                              fit: BoxFit.cover,
                            ),
                          ),
                  ),
                  if (images.length > 1)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          images.length,
                          (i) => Container(
                            width: _currentImage == i ? 18 : 7,
                            height: 7,
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            decoration: BoxDecoration(
                              color: _currentImage == i
                                  ? indigoAccent
                                  : textfieldGrey,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if ((raw['p_categories'] ?? '').toString().isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: indigoSoft,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            raw['p_categories'].toString(),
                            style: const TextStyle(
                              color: indigoAccent,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      const SizedBox(width: 8),
                      if ((raw['p_subcategories'] ?? '').toString().isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: lightGrey,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            raw['p_subcategories'].toString(),
                            style: const TextStyle(
                              color: mutedText,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      const Spacer(),
                      if (isFeatured)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: emeraldSoft,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Featured',
                            style: TextStyle(
                              color: green,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    (raw['p_name'] ?? '').toString(),
                    style: const TextStyle(
                      color: slateText,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        'Rs.${raw['p_prices'] ?? '0'}',
                        style: const TextStyle(
                          color: indigoAccent,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.star_rounded,
                          color: amberColor, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        rating.toStringAsFixed(1),
                        style: const TextStyle(
                          color: slateText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Icon(Icons.favorite, color: red, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        '$wishlistCount',
                        style: const TextStyle(
                          color: slateText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: cardBorder),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const SizedBox(
                              width: 100,
                              child: Text(
                                'Stock',
                                style: TextStyle(
                                  color: mutedText,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              '${raw['p_quentity'] ?? '0'} units available',
                              style: const TextStyle(
                                color: slateText,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        if (colors.isNotEmpty) ...[
                          const Divider(height: 20),
                          Row(
                            children: [
                              const SizedBox(
                                width: 100,
                                child: Text(
                                  'Colors',
                                  style: TextStyle(
                                    color: mutedText,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Wrap(
                                spacing: 8,
                                children: List.generate(colors.length, (i) {
                                  final selected = _selectedColorIdx == i;
                                  return GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _selectedColorIdx = i;
                                        _currentImage = 0;
                                      });
                                      if (_pageController.hasClients) {
                                        _pageController.jumpToPage(0);
                                      }
                                    },
                                    child: Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: Color(colors[i]),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: selected
                                              ? indigoAccent
                                              : cardBorder,
                                          width: selected ? 3 : 1,
                                        ),
                                      ),
                                      child: selected
                                          ? const Icon(Icons.check,
                                              color: white, size: 16)
                                          : null,
                                    ),
                                  );
                                }),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: cardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Description',
                          style: TextStyle(
                            color: slateText,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          (raw['p_description'] ?? 'No description provided.')
                              .toString(),
                          style: const TextStyle(
                            color: mutedText,
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
