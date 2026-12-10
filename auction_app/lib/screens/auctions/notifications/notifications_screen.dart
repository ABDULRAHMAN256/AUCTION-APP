import 'package:flutter/material.dart';

enum NotificationCategory {
  auction,
  account,
  system,
}

class AppNotification {
  final String id;
  final String title;
  final String message;
  final NotificationCategory category;
  final DateTime createdAt;
  bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.category,
    required this.createdAt,
    this.isRead = false,
  });
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState
    extends State<NotificationsScreen> {
  String _selectedFilter = 'All';

  // ==================================================
  // MOCK NOTIFICATIONS
  // ==================================================

  final List<AppNotification> _notifications = [
    AppNotification(
      id: '1',
      title: 'You have been outbid!',
      message:
          'Another bidder has placed a higher bid on Toyota Land Cruiser V8. Place a new bid to stay competitive.',
      category: NotificationCategory.auction,
      createdAt: DateTime.now().subtract(
        const Duration(minutes: 8),
      ),
    ),

    AppNotification(
      id: '2',
      title: 'Auction ending soon',
      message:
          'The JCB 3CX Backhoe auction is approaching its closing time.',
      category: NotificationCategory.auction,
      createdAt: DateTime.now().subtract(
        const Duration(minutes: 35),
      ),
    ),

    AppNotification(
      id: '3',
      title: 'Bid successfully placed',
      message:
          'Your bid has been successfully submitted. You can view your bid history for details.',
      category: NotificationCategory.auction,
      createdAt: DateTime.now().subtract(
        const Duration(hours: 2),
      ),
      isRead: true,
    ),

    AppNotification(
      id: '4',
      title: 'Welcome to the Auction Platform',
      message:
          'Your account is ready. Explore listings, place bids and discover opportunities.',
      category: NotificationCategory.account,
      createdAt: DateTime.now().subtract(
        const Duration(days: 1),
      ),
      isRead: true,
    ),

    AppNotification(
      id: '5',
      title: 'Auction listing approved',
      message:
          'Your submitted listing has been approved and is ready for auction.',
      category: NotificationCategory.auction,
      createdAt: DateTime.now().subtract(
        const Duration(days: 2),
      ),
    ),

    AppNotification(
      id: '6',
      title: 'Account security reminder',
      message:
          'Keep your account secure by using a strong, unique password.',
      category: NotificationCategory.account,
      createdAt: DateTime.now().subtract(
        const Duration(days: 3),
      ),
      isRead: true,
    ),
  ];

  // ==================================================
  // COUNTS
  // ==================================================

  int get _unreadCount {
    return _notifications.where((n) => !n.isRead).length;
  }

  int get _totalCount {
    return _notifications.length;
  }

  // ==================================================
  // FILTERING
  // ==================================================

  List<AppNotification> get _filteredNotifications {
    switch (_selectedFilter) {
      case 'Unread':
        return _notifications
            .where((notification) => !notification.isRead)
            .toList();

      case 'Auctions':
        return _notifications
            .where(
              (notification) =>
                  notification.category ==
                  NotificationCategory.auction,
            )
            .toList();

      case 'Account':
        return _notifications
            .where(
              (notification) =>
                  notification.category ==
                  NotificationCategory.account,
            )
            .toList();

      default:
        return _notifications;
    }
  }

  // ==================================================
  // MARK AS READ
  // ==================================================

  void _markAsRead(AppNotification notification) {
    if (notification.isRead) return;

    setState(() {
      notification.isRead = true;
    });
  }

  void _markAllAsRead() {
    if (_unreadCount == 0) return;

    setState(() {
      for (final notification in _notifications) {
        notification.isRead = true;
      }
    });

    _showMessage('All notifications marked as read.');
  }

  // ==================================================
  // DELETE
  // ==================================================

  void _deleteNotification(AppNotification notification) {
    setState(() {
      _notifications.removeWhere(
        (item) => item.id == notification.id,
      );
    });

    _showMessage('Notification deleted.');
  }

  // ==================================================
  // CLEAR ALL
  // ==================================================

  Future<void> _clearAllNotifications() async {
    if (_notifications.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Clear all notifications?'),
          content: const Text(
            'This will remove all notifications from this screen.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.red,
              ),
              child: const Text('Clear All'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _notifications.clear();
    });

    _showMessage('All notifications cleared.');
  }

  // ==================================================
  // REFRESH
  // ==================================================

  Future<void> _refreshNotifications() async {
    // Currently refreshing mock data.
    // Backend notification loading will be added later.
    await Future.delayed(
      const Duration(milliseconds: 500),
    );

    if (!mounted) return;

    setState(() {});
  }

  // ==================================================
  // MESSAGES
  // ==================================================

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ==================================================
  // TIME FORMATTING
  // ==================================================

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    }

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    }

    if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    }

    if (difference.inDays == 1) {
      return 'Yesterday';
    }

    if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    }

    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }

  // ==================================================
  // CATEGORY
  // ==================================================

  IconData _categoryIcon(NotificationCategory category) {
    switch (category) {
      case NotificationCategory.auction:
        return Icons.gavel_rounded;

      case NotificationCategory.account:
        return Icons.person_outline_rounded;

      case NotificationCategory.system:
        return Icons.notifications_outlined;
    }
  }

  Color _categoryColor(NotificationCategory category) {
    switch (category) {
      case NotificationCategory.auction:
        return Theme.of(context).colorScheme.primary;

      case NotificationCategory.account:
        return Colors.teal;

      case NotificationCategory.system:
        return Colors.orange;
    }
  }

  String _categoryLabel(NotificationCategory category) {
    switch (category) {
      case NotificationCategory.auction:
        return 'AUCTION';

      case NotificationCategory.account:
        return 'ACCOUNT';

      case NotificationCategory.system:
        return 'SYSTEM';
    }
  }

  // ==================================================
  // FILTER CHIPS
  // ==================================================

  Widget _buildFilters() {
    final filters = [
      'All',
      'Unread',
      'Auctions',
      'Account',
    ];

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (_, _) =>
            const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = filters[index];
          final selected = _selectedFilter == filter;

          return ChoiceChip(
            label: Text(filter),
            selected: selected,
            onSelected: (_) {
              setState(() {
                _selectedFilter = filter;
              });
            },
            selectedColor: Theme.of(context).colorScheme.primary,
            backgroundColor: Theme.of(context).colorScheme.surface,
            labelStyle: TextStyle(
              color: selected
                  ? Colors.white
                  : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
              fontWeight: selected
                  ? FontWeight.w600
                  : FontWeight.normal,
            ),
            side: BorderSide(
              color: selected
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).dividerColor,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
          );
        },
      ),
    );
  }

 
  // SUMMARY HEADER
 
 Widget _buildSummaryHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
             Color.fromARGB(255, 10, 24, 43),
            Color.fromARGB(255, 9, 24, 43),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            height: 58,
            width: 58,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.notifications_active_outlined,
              color: Theme.of(context).colorScheme.surface,
              size: 30,
            ),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Notifications',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  _unreadCount == 0
                      ? 'You are all caught up!'
                      : 'You have $_unreadCount unread notifications',
                  style: TextStyle(
                    color: Colors.white.withValues(
                      alpha: 0.85,
                    ),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              '$_totalCount',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================================================
  // NOTIFICATION CARD
  // ==================================================

  Widget _buildNotificationCard(
    AppNotification notification,
  ) {
    final color = _categoryColor(notification.category);
    final icon = _categoryIcon(notification.category);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: notification.isRead
            ? Theme.of(context).colorScheme.surface
            : Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: notification.isRead
              ? Theme.of(context).dividerColor
              : Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _markAsRead(notification),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ICON
              Container(
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 23,
                ),
              ),

              const SizedBox(width: 12),

              // CONTENT
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: TextStyle(
                              fontWeight: notification.isRead
                                  ? FontWeight.w600
                                  : FontWeight.bold,
                              fontSize: 14,
                              color: const Color(0xFF202536),
                            ),
                          ),
                        ),

                        if (!notification.isRead)
                          Container(
                            margin: const EdgeInsets.only(
                              left: 6,
                              top: 5,
                            ),
                            height: 8,
                            width: 8,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    Text(
                      notification.message,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),

                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            _categoryLabel(
                              notification.category,
                            ),
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w700,
                              fontSize: 10,
                            ),
                          ),
                        ),

                        const SizedBox(width: 8),

                        Icon(
                          Icons.access_time,
                          size: 13,
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                        ),

                        const SizedBox(width: 4),

                        Text(
                          _formatTime(notification.createdAt),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 4),

              // DELETE
              IconButton(
                onPressed: () =>
                    _deleteNotification(notification),
                icon: Icon(
                  Icons.close,
                  size: 18,
                  color: Colors.grey.shade500,
                ),
                tooltip: 'Delete notification',
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================================================
  // EMPTY STATE
  // ==================================================

  Widget _buildEmptyState() {
    String title;
    String message;
    IconData icon;

    if (_selectedFilter == 'Unread') {
      title = 'All caught up!';
      message = 'You have no unread notifications.';
      icon = Icons.done_all;
    } else if (_selectedFilter == 'Auctions') {
      title = 'No auction notifications';
      message = 'Auction activity will appear here.';
      icon = Icons.gavel_outlined;
    } else if (_selectedFilter == 'Account') {
      title = 'No account notifications';
      message = 'Account updates will appear here.';
      icon = Icons.person_outline;
    } else {
      title = 'No notifications';
      message = 'You have no notifications at the moment.';
      icon = Icons.notifications_none;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 45,
        horizontal: 24,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Container(
            height: 75,
            width: 75,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.07),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 35,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),

          const SizedBox(height: 18),

          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // ==================================================
  // BUILD
  // ==================================================

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredNotifications;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,

      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Theme.of(context).colorScheme.surface,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        elevation: 0,
        actions: [
          if (_notifications.isNotEmpty)
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'read') {
                  _markAllAsRead();
                } else if (value == 'clear') {
                  _clearAllNotifications();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'read',
                  child: Row(
                    children: [
                      Icon(
                        Icons.done_all,
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Text('Mark all as read'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'clear',
                  child: Row(
                    children: [
                      Icon(
                        Icons.delete_outline,
                        size: 20,
                        color: Colors.red,
                      ),
                      SizedBox(width: 10),
                      Text('Clear all'),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: _refreshNotifications,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // SUMMARY
            _buildSummaryHeader(),

            const SizedBox(height: 20),

            // FILTERS
            _buildFilters(),

            const SizedBox(height: 18),

            // SECTION HEADER
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Recent Activity',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                ),

                if (_unreadCount > 0)
                  TextButton(
                    onPressed: _markAllAsRead,
                    child: Text(
                      'Mark all read',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 12),

            // NOTIFICATIONS
            if (filtered.isEmpty)
              _buildEmptyState()
            else
              ...filtered.map(
                (notification) =>
                    _buildNotificationCard(notification),
              ),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}
