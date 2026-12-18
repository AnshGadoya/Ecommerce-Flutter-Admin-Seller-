import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/views/home/order_screen/component/order_placed_detail.dart';
import 'package:emart_seller/views/home/order_screen/order_controller.dart';
import 'package:emart_seller/views/widget/appbar_widget.dart';
import 'package:emart_seller/views/widget/ourButton.dart';
import 'package:get/get.dart';

class OrderDetail extends StatefulWidget {
  final dynamic data;
  const OrderDetail({super.key, required this.data});

  @override
  State<OrderDetail> createState() => _OrderDetailState();
}

class _OrderDetailState extends State<OrderDetail> {
  final OrderController controller = Get.find<OrderController>();

  @override
  void initState() {
    super.initState();
    final raw = _rawData;
    controller.getOrders(raw);
    controller.confirm.value = raw['order_confirmed'] == true;
    controller.ondelivery.value = raw['order_on_delivery'] == true;
    controller.delivery.value = raw['order_delivered'] == true;
  }

  Map<String, dynamic> get _rawData {
    if (widget.data is DocumentSnapshot) {
      return (widget.data as DocumentSnapshot).data() as Map<String, dynamic>? ??
          {};
    }
    return widget.data as Map<String, dynamic>? ?? {};
  }

  String get _currentStatusLabel {
    if (controller.delivery.value) return 'Delivered';
    if (controller.ondelivery.value) return 'On Delivery';
    if (controller.confirm.value) return 'Confirmed';
    return 'Order Placed';
  }

  @override
  Widget build(BuildContext context) {
    final raw = _rawData;
    final ts = raw['order_date'];
    final orderDate = ts is Timestamp ? ts.toDate() : DateTime.now();
    final isCod = raw['payment_method'] == 'Cash on delivery';

    return Obx(
      () => Scaffold(
        backgroundColor: scaffoldBg,
        appBar: AppBar(
          leading: const BackButton(color: slateText),
          title: Text(
            'Order #${raw['order_code'] ?? ''}',
            style: const TextStyle(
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
        bottomNavigationBar: !controller.confirm.value
            ? SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: commonButton(
                    color: green,
                    title: "Confirm Order",
                    onPress: () async {
                      controller.confirm(true);
                      await controller.changeStatus(
                        title: "order_confirmed",
                        status: true,
                        docId: widget.data.id,
                      );
                      if (context.mounted) {
                        VxToast.show(context, msg: 'Order Confirmed');
                      }
                    },
                  ),
                ),
              )
            : null,
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Order Progress Stepper
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Fulfillment Progress',
                      style: TextStyle(
                        color: slateText,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        _StepDot(label: 'Placed', active: true),
                        _StepLine(active: controller.confirm.value),
                        _StepDot(
                            label: 'Confirmed',
                            active: controller.confirm.value),
                        _StepLine(active: controller.ondelivery.value),
                        _StepDot(
                            label: 'Shipping',
                            active: controller.ondelivery.value),
                        _StepLine(active: controller.delivery.value),
                        _StepDot(
                            label: 'Delivered',
                            active: controller.delivery.value),
                      ],
                    ),
                    if (controller.confirm.value) ...[
                      const Divider(height: 24),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        activeThumbColor: green,
                        value: controller.confirm.value,
                        onChanged: (value) {
                          controller.confirm.value = value;
                          controller.changeStatus(
                            title: "order_confirmed",
                            status: value,
                            docId: widget.data.id,
                          );
                        },
                        title: const Text(
                          "Order Confirmed",
                          style: TextStyle(
                              color: slateText, fontWeight: FontWeight.w600),
                        ),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        activeThumbColor: green,
                        value: controller.ondelivery.value,
                        onChanged: (value) {
                          controller.ondelivery.value = value;
                          controller.changeStatus(
                            title: "order_on_delivery",
                            status: value,
                            docId: widget.data.id,
                          );
                        },
                        title: const Text(
                          "On Delivery",
                          style: TextStyle(
                              color: slateText, fontWeight: FontWeight.w600),
                        ),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        activeThumbColor: green,
                        value: controller.delivery.value,
                        onChanged: (value) {
                          controller.delivery.value = value;
                          controller.changeStatus(
                            title: "order_delivered",
                            status: value,
                            docId: widget.data.id,
                          );
                        },
                        title: const Text(
                          "Delivered",
                          style: TextStyle(
                              color: slateText, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Order Details Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Order Summary',
                      style: TextStyle(
                        color: slateText,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    orderPlaceDetails(
                      title1: "Order Code",
                      d1: "${raw["order_code"] ?? ''}",
                      title2: "Shipping Method",
                      d2: "${raw['shipping_method'] ?? 'Standard'}",
                    ),
                    orderPlaceDetails(
                      title1: "Order Date",
                      d1: formatDateShort(orderDate),
                      title2: "Payment Method",
                      d2: "${raw['payment_method'] ?? ''}",
                    ),
                    orderPlaceDetails(
                      title1: "Payment Status",
                      d1: isCod ? "Unpaid (COD)" : "Paid",
                      d1Color: isCod ? red : green,
                      title2: "Delivery Status",
                      d2: _currentStatusLabel,
                      d2Color: indigoAccent,
                    ),
                    const Divider(height: 20),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Shipping Address",
                                style: TextStyle(
                                  color: mutedText,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                [
                                  raw['order_by_email'],
                                  raw['order_by_address'],
                                  raw['order_by_city'],
                                  raw['order_by_state'],
                                  raw['order_by_phone'],
                                  raw['order_by_postelcode'],
                                ]
                                    .where((e) =>
                                        e != null && e.toString().isNotEmpty)
                                    .join('\n'),
                                style: const TextStyle(
                                  color: slateText,
                                  fontSize: 13,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              "Total Amount",
                              style: TextStyle(
                                color: mutedText,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Rs.${raw["total_amount"] ?? '0'}",
                              style: const TextStyle(
                                color: indigoAccent,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Ordered Products Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ordered Items (${controller.orders.length})',
                      style: const TextStyle(
                        color: slateText,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (controller.orders.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          'No vendor items found in this order.',
                          style: TextStyle(color: mutedText),
                        ),
                      )
                    else
                      ...controller.orders.map((item) {
                        final colorVal = item['color'];
                        return Column(
                          children: [
                            orderPlaceDetails(
                              title1: "${item['title'] ?? 'Item'}",
                              d1: "Qty: ${item['qty'] ?? 1}",
                              title2: "Subtotal",
                              d2: "Rs.${item['tprice'] ?? '0'}",
                              d2Color: indigoAccent,
                            ),
                            if (colorVal is int)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Row(
                                  children: [
                                    const Text(
                                      'Color: ',
                                      style: TextStyle(
                                          color: mutedText, fontSize: 12),
                                    ),
                                    Container(
                                      height: 16,
                                      width: 24,
                                      decoration: BoxDecoration(
                                        color: Color(colorVal),
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(color: cardBorder),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            const Divider(height: 20),
                          ],
                        );
                      }),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepDot extends StatelessWidget {
  final String label;
  final bool active;

  const _StepDot({required this.label, required this.active});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: active ? green : lightGrey,
            shape: BoxShape.circle,
            border: Border.all(color: active ? green : cardBorder),
          ),
          child: Icon(
            active ? Icons.check : Icons.circle,
            size: active ? 14 : 8,
            color: active ? white : mutedText,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: active ? slateText : mutedText,
          ),
        ),
      ],
    );
  }
}

class _StepLine extends StatelessWidget {
  final bool active;

  const _StepLine({required this.active});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 16),
        color: active ? green : cardBorder,
      ),
    );
  }
}
