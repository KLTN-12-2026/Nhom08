import 'package:flutter/material.dart';
import 'package:trove/core/config/themes/app_colors.dart';
import 'package:trove/presentation/widgets/api_mode_badge.dart';
import 'package:trove/presentation/widgets/custom_app_bar.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({Key? key}) : super(key: key);

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  int _selectedTabIndex = 0;
  int _currentPage = 2;
  int _totalPages = 15;

  final List<String> _tabs = ['All', 'System', 'Activity', 'Offers'];

  // Sample notification data
  final List<NotificationItem> _notifications = [
    NotificationItem(
      id: '1',
      title: 'New Review Received',
      description:
          'Sarah left a 5-star review for your recent order. Thanks for the great service!',
      timestamp: '2m ago',
      icon: Icons.star,
      iconColor: primaryColor,
      backgroundColor: const Color(0xFFFFF8E1),
      isHighlighted: true,
    ),
    NotificationItem(
      id: '2',
      title: 'Special Offer',
      description: 'Get 20% off your next order! Use code SAVE20 at checkout.',
      timestamp: '5m ago',
      icon: Icons.card_giftcard,
      iconColor: primaryColor,
      backgroundColor: const Color(0xFFFFF8E1),
      isHighlighted: true,
    ),
    NotificationItem(
      id: '3',
      title: 'Order Delivered',
      description:
          'Your order #1234 has been successfully delivered to your address.',
      timestamp: '1h ago',
      icon: Icons.local_shipping,
      iconColor: textSecondary,
      backgroundColor: white,
      isHighlighted: false,
    ),
    NotificationItem(
      id: '4',
      title: 'System Update',
      description:
          'App updated to version 2.1.5 with bug fixes and improvements.',
      timestamp: '3h ago',
      icon: Icons.notifications,
      iconColor: textSecondary,
      backgroundColor: white,
      isHighlighted: false,
    ),
    NotificationItem(
      id: '5',
      title: 'New Favorite',
      description: 'Mike added your restaurant to their favorites list.',
      timestamp: '5h ago',
      icon: Icons.favorite,
      iconColor: textSecondary,
      backgroundColor: white,
      isHighlighted: false,
    ),
    NotificationItem(
      id: '6',
      title: 'Reminder',
      description: 'Don\'t forget to rate your recent dining experience.',
      timestamp: '1d ago',
      icon: Icons.event_note,
      iconColor: textSecondary,
      backgroundColor: white,
      isHighlighted: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundPrimary,
      appBar: CustomAppBar(
        backgroundColor: backgroundPrimary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: 'Thông báo',
      ),
      body: Column(
        children: [
          // Tab Bar
          _buildTabBar(),

          // Notifications List
          Expanded(
            child: _buildNotificationsList(),
          ),

          // Pagination
          _buildPagination(),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: _tabs.asMap().entries.map((entry) {
          int index = entry.key;
          String tab = entry.value;
          bool isSelected = index == _selectedTabIndex;

          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedTabIndex = index;
                });
              },
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? primaryColor : backgroundSecondary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  tab,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isSelected ? white : textSecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildNotificationsList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: _notifications.length,
      itemBuilder: (context, index) {
        final notification = _notifications[index];
        return _buildNotificationCard(notification);
      },
    );
  }

  Widget _buildNotificationCard(NotificationItem notification) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: notification.backgroundColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: notification.isHighlighted
                    ? textColor
                    : backgroundSecondary,
                shape: BoxShape.circle,
              ),
              child: Icon(
                notification.icon,
                color: notification.iconColor,
                size: 20,
              ),
            ),

            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: const TextStyle(
                            color: textColor,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        notification.timestamp,
                        style: const TextStyle(
                          color: textTertiary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notification.description,
                    style: const TextStyle(
                      color: textSecondary,
                      fontSize: 14,
                      height: 1.4,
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

  Widget _buildPagination() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: backgroundSecondary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: _currentPage > 1
                ? () {
                    setState(() {
                      _currentPage--;
                    });
                  }
                : null,
            icon: const Icon(Icons.arrow_back_ios, color: textColor, size: 16),
          ),
          Text(
            '$_currentPage / $_totalPages',
            style: const TextStyle(
              color: textColor,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          IconButton(
            onPressed: _currentPage < _totalPages
                ? () {
                    setState(() {
                      _currentPage++;
                    });
                  }
                : null,
            icon:
                const Icon(Icons.arrow_forward_ios, color: textColor, size: 16),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Notifications'),
        content: const Text('Filter options will be implemented here.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class NotificationItem {
  final String id;
  final String title;
  final String description;
  final String timestamp;
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final bool isHighlighted;

  NotificationItem({
    required this.id,
    required this.title,
    required this.description,
    required this.timestamp,
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.isHighlighted,
  });
}
