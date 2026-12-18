import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/services/store_services.dart';
import 'package:emart_seller/views/home/order_screen/order_controller.dart';
import 'package:emart_seller/views/home/order_screen/order_detail.dart';
import 'package:emart_seller/views/widget/appbar_widget.dart';
import 'package:emart_seller/views/widget/loading_indicator.dart';
import 'package:get/get.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  final OrderController controller = Get.put(OrderController());
  String _statusFilter = 'All';

  String _deliveryLabel(Map<String, dynamic> data) {
    if (data['order_delivered'] == true) return 'Delivered';
    if (data['order_on_delivery'] == true) return 'On Delivery';
    if (data['order_confirmed'] == true) return 'Confirmed';
    return 'Pending';
  }

  Color _statusFg(String status) {
    switch (status) {
      case 'Delivered':
        return green;
      case 'On Delivery':
        return amberColor;
      case 'Confirmed':
        return skyColor;
      default:
        return indigoAccent;
    }
  }

  Color _statusBg(String status) {
    switch (status) {
      case 'Delivered':
        return emeraldSoft;
      case 'On Delivery':
        return amberSoft;
      case 'Confirmed':
        return skySoft;
      default:
        return indigoSoft;
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = currentUid;

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: appBarWidget(title: orders),
      body: uid.isEmpty
          ? const Center(child: Text('Please sign in to view orders'))
          : Column(
              children: [
                Container(
                  color: cardBg,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        'All',
                        'Pending',
                        'Confirmed',
                        'On Delivery',
                        'Delivered',
                      ].map((status) {
                        final selected = _statusFilter == status;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(status),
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
                            onSelected: (_) =>
                                setState(() => _statusFilter = status),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const Divider(height: 1, color: cardBorder),
                Expanded(
                  child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: StoreServices.getOrder(uid),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return loadingIndicator();
                      }
                      final allDocs = snapshot.data!.docs;
                      final filtered = allDocs.where((doc) {
                        if (_statusFilter == 'All') return true;
                        return _deliveryLabel(doc.data()) == _statusFilter;
                      }).toList();

                      // Sort newest first if order_date exists
                      filtered.sort((a, b) {
                        final aTs = a.data()['order_date'];
                        final bTs = b.data()['order_date'];
                        if (aTs is Timestamp && bTs is Timestamp) {
                          return bTs.compareTo(aTs);
                        }
                        return 0;
                      });

                      if (filtered.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.receipt_long_outlined,
                                  size: 48, color: mutedText),
                              const SizedBox(height: 10),
                              Text(
                                allDocs.isEmpty
                                    ? 'No orders yet'
                                    : 'No $_statusFilter orders',
                                style: const TextStyle(
                                  color: slateText,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final doc = filtered[index];
                          final data = doc.data();
                          final ts = data['order_date'];
                          final date = ts is Timestamp
                              ? ts.toDate()
                              : DateTime.now();
                          final status = _deliveryLabel(data);
                          final isCod =
                              data['payment_method'] == 'Cash on delivery';

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: cardBorder),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => Get.to(() => OrderDetail(data: doc)),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '#${data['order_code'] ?? doc.id}',
                                            style: const TextStyle(
                                              color: slateText,
                                              fontSize: 15,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: _statusBg(status),
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            status,
                                            style: TextStyle(
                                              color: _statusFg(status),
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.calendar_today_outlined,
                                          size: 14,
                                          color: mutedText,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          formatDateShort(date),
                                          style: const TextStyle(
                                            color: mutedText,
                                            fontSize: 12,
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Icon(
                                          Icons.payments_outlined,
                                          size: 14,
                                          color: isCod ? red : green,
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          isCod ? 'Unpaid (COD)' : 'Paid',
                                          style: TextStyle(
                                            color: isCod ? red : green,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const Spacer(),
                                        Text(
                                          'Rs.${data['total_amount'] ?? '0'}',
                                          style: const TextStyle(
                                            color: indigoAccent,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800,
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
