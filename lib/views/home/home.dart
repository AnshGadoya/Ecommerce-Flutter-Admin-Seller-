import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/controller/home_controller.dart';
import 'package:emart_seller/views/home/home_screen/home_screen.dart';
import 'package:emart_seller/views/home/order_screen/order_screen.dart';
import 'package:emart_seller/views/home/product_screen/product_screen.dart';
import 'package:emart_seller/views/home/profile_screen/profile_screen.dart';
import 'package:get/get.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final HomeController controller = Get.put(HomeController());
  late final PageController _pageController;
  late final Worker _navWorker;
  bool _isAnimating = false;

  static const _navBody = [
    HomeScreen(),
    ProductScreen(),
    OrderScreen(),
    ProfileScreen(),
  ];

  static const _navItems = [
    (
      icon: Icons.dashboard_outlined,
      activeIcon: Icons.dashboard_rounded,
      label: 'Home',
    ),
    (
      icon: Icons.inventory_2_outlined,
      activeIcon: Icons.inventory_2_rounded,
      label: product,
    ),
    (
      icon: Icons.receipt_long_outlined,
      activeIcon: Icons.receipt_long_rounded,
      label: orders,
    ),
    (
      icon: Icons.storefront_outlined,
      activeIcon: Icons.storefront_rounded,
      label: setting,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: controller.navIndex.value);
    _navWorker = ever<int>(controller.navIndex, (index) async {
      if (!_pageController.hasClients) return;
      final currentPage = _pageController.page?.round() ?? index;
      if (currentPage == index) return;
      _isAnimating = true;
      await _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
      _isAnimating = false;
    });
  }

  @override
  void dispose() {
    _navWorker.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: PageView(
        controller: _pageController,
        physics: const BouncingScrollPhysics(),
        onPageChanged: (index) {
          if (!_isAnimating && controller.navIndex.value != index) {
            controller.navIndex.value = index;
          }
        },
        children: _navBody,
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 10),
          child: Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: cardBorder),
              boxShadow: [
                BoxShadow(
                  color: slateText.withValues(alpha: 0.10),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Obx(
              () {
                final current = controller.navIndex.value;
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(_navItems.length, (index) {
                    final item = _navItems[index];
                    final selected = current == index;
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => controller.navIndex.value = index,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOutCubic,
                        padding: EdgeInsets.symmetric(
                          horizontal: selected ? 14 : 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: selected ? indigoSoft : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              selected ? item.activeIcon : item.icon,
                              size: 21,
                              color: selected ? indigoAccent : mutedText,
                            ),
                            if (selected) ...[
                              const SizedBox(width: 6),
                              Text(
                                item.label,
                                maxLines: 1,
                                softWrap: false,
                                style: const TextStyle(
                                  color: indigoAccent,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
