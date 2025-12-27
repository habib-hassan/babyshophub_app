import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/order_viewmodel.dart';
import '../../viewmodel/auth_viewmodel.dart';
import '../../models/order_model.dart';

class OrderDetailsScreen extends StatefulWidget {
  final int orderId;

  const OrderDetailsScreen({
    Key? key,
    required this.orderId,
  }) : super(key: key);

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  OrderModel? _order;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadOrderDetails();
  }

  Future<void> _loadOrderDetails() async {
    final authVM = context.read<AuthViewModel>();
    final orderVM = context.read<OrderViewModel>();

    if (authVM.token == null) {
      setState(() {
        _error = 'Authentication required';
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final order = await orderVM.getOrderDetails(widget.orderId, authVM.token!);
      setState(() {
        _order = order;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load order details';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: Text(
          'Order #${widget.orderId}',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.pink[400]),
            onPressed: _loadOrderDetails,
          ),
        ],
      ),
      body: _isLoading
          ? _buildLoadingState()
          : _error != null
          ? _buildErrorState()
          : _order == null
          ? _buildEmptyState()
          : RefreshIndicator(
        onRefresh: _loadOrderDetails,
        color: Colors.pink[400],
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: _buildOrderDetails(_order!),
        ),
      ),
    );
  }

  Widget _buildOrderDetails(OrderModel order) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Order summary
        _buildOrderSummary(order),
        const SizedBox(height: 20),

        // Order items
        _buildOrderItems(order),
        const SizedBox(height: 20),

        // Order timeline based on status
        _buildOrderTimeline(order),
        const SizedBox(height: 20),

        // Action buttons
        _buildActionButtons(order),
      ],
    );
  }

  Widget _buildOrderSummary(OrderModel order) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        children: [
          _buildSummaryRow('Order ID', order.orderNumber),
          _buildDivider(),
          _buildSummaryRow('Order Date', order.formattedDate),
          _buildDivider(),
          _buildSummaryRow('Status', order.status, status: true),
          _buildDivider(),
          _buildSummaryRow('Payment', order.paymentStatus, status: true),
          _buildDivider(),
          _buildSummaryRow('Total Amount', '\$${order.totalAmount.toStringAsFixed(2)}', isAmount: true),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool status = false, bool isAmount = false}) {
    Color getStatusColor(String statusValue) {
      switch (statusValue.toLowerCase()) {
        case 'completed':
        case 'delivered':
        case 'paid':
          return Colors.green;
        case 'processing':
          return Colors.orange;
        case 'pending':
          return Colors.yellow[700]!;
        case 'cancelled':
          return Colors.red;
        default:
          return Colors.grey;
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          if (status)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: getStatusColor(value).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: getStatusColor(value)),
              ),
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: getStatusColor(value),
                ),
              ),
            )
          else
            Text(
              value,
              style: TextStyle(
                fontSize: isAmount ? 18 : 14,
                fontWeight: isAmount ? FontWeight.bold : FontWeight.w500,
                color: isAmount ? Colors.black87 : Colors.grey[700],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      color: Colors.grey[200],
    );
  }

  Widget _buildOrderItems(OrderModel order) {
    double subtotal = order.items.fold(0.0, (sum, item) => sum + (item.price * item.quantity));
    double shipping = order.totalAmount > 1000 ? 0 : 100.0; // Free shipping over 1000
    double tax = subtotal * 0.15; // 15% tax
    double total = subtotal + shipping + tax;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Order Items',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),

          // Real order items
          for (var i = 0; i < order.items.length; i++)
            Column(
              children: [
                _buildOrderItem(order.items[i]),
                if (i < order.items.length - 1) _buildDivider(),
              ],
            ),

          const SizedBox(height: 16),
          _buildSummaryRow('Subtotal', '\$${subtotal.toStringAsFixed(2)}'),
          _buildDivider(),
          _buildSummaryRow('Shipping', shipping == 0 ? 'FREE' : '\$${shipping.toStringAsFixed(2)}'),
          _buildDivider(),
          _buildSummaryRow('Tax (15%)', '\$${tax.toStringAsFixed(2)}'),
          _buildDivider(),
          _buildSummaryRow('Total', '\$${total.toStringAsFixed(2)}', isAmount: true),
        ],
      ),
    );
  }

  Widget _buildOrderItem(OrderItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Colors.grey[100],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: item.productImage != null && item.productImage!.isNotEmpty
                  ? Image.network(
                item.productImage!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.shopping_bag,
                    size: 20,
                    color: Colors.grey[400],
                  );
                },
              )
                  : Icon(
                Icons.shopping_bag,
                size: 20,
                color: Colors.grey[400],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  'Qty: ${item.quantity} × \$${item.price.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Text(
            '\$${(item.price * item.quantity).toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderTimeline(OrderModel order) {
    List<TimelineEvent> events = _getTimelineEvents(order);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Order Timeline',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          ...events.map((event) => _buildTimelineEvent(event)),
        ],
      ),
    );
  }

  List<TimelineEvent> _getTimelineEvents(OrderModel order) {
    List<TimelineEvent> events = [
      TimelineEvent('Order Placed', order.formattedDate, true),
      TimelineEvent('Payment Confirmed', order.formattedDate, order.paymentStatus.toLowerCase() == 'paid'),
    ];

    if (order.status.toLowerCase() == 'processing') {
      events.add(TimelineEvent('Processing', 'In progress', true));
      events.add(TimelineEvent('Shipped', 'Not yet', false));
      events.add(TimelineEvent('Delivered', 'Expected soon', false));
    } else if (order.status.toLowerCase() == 'shipped') {
      events.add(TimelineEvent('Processing', 'Completed', true));
      events.add(TimelineEvent('Shipped', 'In transit', true));
      events.add(TimelineEvent('Delivered', 'Expected soon', false));
    } else if (order.status.toLowerCase() == 'completed' || order.status.toLowerCase() == 'delivered') {
      events.add(TimelineEvent('Processing', 'Completed', true));
      events.add(TimelineEvent('Shipped', 'Completed', true));
      events.add(TimelineEvent('Delivered', 'Completed', true));
    } else if (order.status.toLowerCase() == 'cancelled') {
      events.add(TimelineEvent('Order Cancelled', order.formattedDate, true));
    }

    return events;
  }

  Widget _buildTimelineEvent(TimelineEvent event) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: event.completed ? Colors.pink[400] : Colors.grey[300],
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: event.completed ? Colors.pink[400]! : Colors.grey[300]!,
                    width: 2,
                  ),
                ),
                child: event.completed
                    ? Icon(
                  Icons.check,
                  size: 12,
                  color: Colors.white,
                )
                    : null,
              ),
              if (event != _getTimelineEvents(_order!).last)
                Container(
                  width: 2,
                  height: 40,
                  color: Colors.grey[300],
                ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: event.completed ? Colors.black87 : Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  event.date,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(OrderModel order) {
    final orderVM = context.read<OrderViewModel>();
    final authVM = context.read<AuthViewModel>();

    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: () {
              // Track order functionality
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Track Order'),
                  content: Text('Your order ${order.orderNumber} is currently "${order.status}".'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.pink[400],
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.pink[400]!),
              ),
              elevation: 0,
            ),
            child: const Text('Track Order'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Need Help?'),
                  content: const Text('Contact our customer support for assistance with your order.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        // Implement contact support functionality
                      },
                      child: const Text(
                        'Contact Support',
                        style: TextStyle(color: Colors.pink),
                      ),
                    ),
                  ],
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.pink[400],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: const Text('Need Help?'),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: Colors.pink[400],
            strokeWidth: 3,
          ),
          const SizedBox(height: 20),
          const Text(
            'Loading order details...',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 60,
              color: Colors.red.shade400,
            ),
            const SizedBox(height: 20),
            Text(
              _error ?? 'Failed to load order details',
              style: const TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _loadOrderDetails,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pink[400],
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_bag_outlined,
            size: 80,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 20),
          const Text(
            'Order Not Found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 10),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'The order you are looking for could not be found.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.pink[400],
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
            ),
            child: const Text('Back to Orders'),
          ),
        ],
      ),
    );
  }
}

class TimelineEvent {
  final String title;
  final String date;
  final bool completed;

  TimelineEvent(this.title, this.date, this.completed);
}