import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/lost_found_provider.dart';
import '../models/lost_found_model.dart';

class LostFoundScreen extends StatefulWidget {
  const LostFoundScreen({super.key});

  @override
  State<LostFoundScreen> createState() => LostFoundScreenState();
}

class LostFoundScreenState extends State<LostFoundScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LostFoundProvider>().loadLostFound();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(
        title: const Text(
          'Lost & Found',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue[700],
        elevation: 0,
        actions: [
          Consumer<LostFoundProvider>(
            builder: (context, provider, child) {
              final unreadCount = provider.unreadContactsCount;
              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications, color: Colors.white),
                    onPressed: () => _showContactRequests(context),
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$unreadCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Lost Items'),
            Tab(text: 'Found Items'),
            Tab(text: 'Matches'),
            Tab(text: 'My Items'),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              children: [
                TextField(
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search items...',
                    prefixIcon: Icon(Icons.search, color: Colors.blue[700]),
                    filled: true,
                    fillColor: Colors.blue[50],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildCategoryChip('All'),
                      ...LostFoundItem.categories.map(
                        (cat) => _buildCategoryChip(cat),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Consumer<LostFoundProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: Colors.blue[700],
                    ),
                  );
                }

                return TabBarView(
                  controller: _tabController,
                  children: [
                    _buildLostItemsList(provider),
                    _buildFoundItemsList(provider),
                    _buildMatchesList(provider),
                    _buildMyItemsList(provider),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddItemDialog(context),
        backgroundColor: Colors.blue[700],
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Report Item',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String category) {
    final isSelected = _selectedCategory == category;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: FilterChip(
        label: Text(category),
        selected: isSelected,
        backgroundColor: Colors.blue[50],
        selectedColor: Colors.blue[700],
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.blue[700],
        ),
        onSelected: (selected) {
          setState(() {
            _selectedCategory = selected ? category : 'All';
          });
        },
      ),
    );
  }

  Widget _buildLostItemsList(LostFoundProvider provider) {
    var items = provider.searchLostItems(_searchQuery);
    items = provider.filterByCategory(items, _selectedCategory);

    if (items.isEmpty) {
      return _buildEmptyState('No lost items found');
    }

    return RefreshIndicator(
      onRefresh: () => provider.loadLostFound(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        itemBuilder: (context, index) {
          return _buildItemCard(items[index], true, provider);
        },
      ),
    );
  }

  Widget _buildFoundItemsList(LostFoundProvider provider) {
    var items = provider.searchFoundItems(_searchQuery);
    items = provider.filterByCategory(items, _selectedCategory);

    if (items.isEmpty) {
      return _buildEmptyState('No found items yet');
    }

    return RefreshIndicator(
      onRefresh: () => provider.loadLostFound(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        itemBuilder: (context, index) {
          return _buildItemCard(items[index], false, provider);
        },
      ),
    );
  }

  Widget _buildMatchesList(LostFoundProvider provider) {
    final matches = provider.findMatches(threshold: 0.5);

    if (matches.isEmpty) {
      return _buildEmptyState('No matches found yet');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: matches.length,
      itemBuilder: (context, index) {
        final match = matches[index];
        final lost = match['lost'] as LostFoundItem;
        final found = match['found'] as LostFoundItem;
        final confidence = match['confidence'] as int;

        return _buildMatchCard(lost, found, confidence, provider);
      },
    );
  }

  Widget _buildMyItemsList(LostFoundProvider provider) {
    final myItems = [
      ...provider.lostItems.where((i) => i.reportedById == provider.userId),
      ...provider.foundItems.where((i) => i.reportedById == provider.userId),
    ];

    if (myItems.isEmpty) {
      return _buildEmptyState('You haven\'t reported any items');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: myItems.length,
      itemBuilder: (context, index) {
        final item = myItems[index];
        final isLost = provider.lostItems.contains(item);
        return _buildItemCard(item, isLost, provider, isMyItem: true);
      },
    );
  }

  Widget _buildItemCard(
    LostFoundItem item,
    bool isLost,
    LostFoundProvider provider, {
    bool isMyItem = false,
  }) {
    final isOwner = item.reportedById == provider.userId;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showItemDetails(item, isLost, provider),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: isLost ? Colors.red[100] : Colors.green[100],
                    child: Icon(
                      isLost ? Icons.cancel : Icons.check_circle,
                      color: isLost ? Colors.red[700] : Colors.green[700],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          item.category,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Chip(
                    label: Text(
                      item.status.toUpperCase(),
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                    backgroundColor: _getStatusColor(item.status),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                item.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.grey[700]),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.location_on, size: 14, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      item.location,
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (item.contactCount > 0) ...[
                    const SizedBox(width: 12),
                    Icon(Icons.contact_mail, size: 14, color: Colors.blue[600]),
                    const SizedBox(width: 4),
                    Text(
                      '${item.contactCount}',
                      style: TextStyle(color: Colors.blue[600], fontSize: 12),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Reported ${item.formattedDate} by ${item.reportedBy}',
                style: TextStyle(fontSize: 11, color: Colors.grey[500]),
              ),
              if (!isOwner && item.status == 'active') ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _showContactDialog(item, isLost, provider),
                    icon: const Icon(Icons.contact_mail, size: 18),
                    label: const Text('Contact Owner'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[700],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMatchCard(
    LostFoundItem lost,
    LostFoundItem found,
    int confidence,
    LostFoundProvider provider,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Match Found!',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[800],
                  ),
                ),
                Chip(
                  label: Text(
                    '$confidence% Match',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  backgroundColor: Colors.green[600],
                ),
              ],
            ),
            const Divider(),
            _buildMatchItem('Lost', lost, Colors.red),
            const SizedBox(height: 8),
            _buildMatchItem('Found', found, Colors.green),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _showItemDetails(lost, true, provider),
                    child: const Text('View Lost Item'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _showItemDetails(found, false, provider),
                    child: const Text('View Found Item'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchItem(String label, LostFoundItem item, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          item.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        Text(
          item.description,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(color: Colors.grey[600], fontSize: 16),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'active':
        return Colors.blue[100]!;
      case 'matched':
        return Colors.orange[100]!;
      case 'claimed':
        return Colors.green[100]!;
      case 'closed':
        return Colors.grey[300]!;
      default:
        return Colors.grey[200]!;
    }
  }

  void _showItemDetails(
    LostFoundItem item,
    bool isLost,
    LostFoundProvider provider,
  ) {
    final isOwner = item.reportedById == provider.userId;
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(24),
          child: ListView(
            controller: scrollController,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: isLost ? Colors.red[100] : Colors.green[100],
                    child: Icon(
                      isLost ? Icons.cancel : Icons.check_circle,
                      color: isLost ? Colors.red[700] : Colors.green[700],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          item.category,
                          style: TextStyle(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildDetailRow(Icons.description, 'Description', item.description),
              _buildDetailRow(Icons.location_on, 'Location', item.location),
              _buildDetailRow(Icons.calendar_today, 'Date', item.formattedDate),
              _buildDetailRow(Icons.person, 'Reported by', item.reportedBy),
              _buildDetailRow(Icons.circle, 'Status', item.status.toUpperCase()),
              if (item.contactCount > 0)
                _buildDetailRow(Icons.contact_mail, 'Contacts', '${item.contactCount} people'),
              if (isOwner && item.phoneNumber != null)
                _buildDetailRow(Icons.phone, 'Phone', item.phoneNumber!),
              if (isOwner && item.email != null)
                _buildDetailRow(Icons.email, 'Email', item.email!),
              const SizedBox(height: 24),
              if (!isOwner && item.status == 'active')
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _showContactDialog(item, isLost, provider);
                  },
                  icon: const Icon(Icons.contact_mail),
                  label: const Text('Contact Owner'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[700],
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
              if (isOwner) ...[
                OutlinedButton.icon(
                  onPressed: () async {
                    await provider.updateItemStatus(item.id, 'claimed', isLost);
                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Item marked as claimed'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.check),
                  label: const Text('Mark as Claimed'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.green[700],
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    await provider.deleteItem(item.id, isLost);
                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Item deleted'),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.delete),
                  label: const Text('Delete Item'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red[700],
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.blue[700]),
          const SizedBox(width: 12),
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }

  void _showContactDialog(
    LostFoundItem item,
    bool isLost,
    LostFoundProvider provider,
  ) {
    if (provider.hasContactedItem(item.id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You have already contacted the owner'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final messageController = TextEditingController(
      text: 'Hi! I think I might have information about your ${isLost ? "lost" : "found"} item.',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Contact Owner'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Send a message to ${item.reportedBy}:',
              style: TextStyle(color: Colors.grey[700]),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: messageController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Type your message...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 20, color: Colors.blue[700]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Your contact info will be shared with the owner',
                      style: TextStyle(fontSize: 12, color: Colors.blue[700]),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final message = messageController.text.trim();
              if (message.isEmpty) {
                return;
              }

              final success = await provider.contactOwner(
                item: item,
                message: message,
                isLost: isLost,
              );

              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'Contact request sent!'
                          : 'Failed to send request',
                    ),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }

  void _showContactRequests(BuildContext context) {
    final provider = context.read<LostFoundProvider>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Contact Requests',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: provider.contactRequests.isEmpty
                    ? Center(
                        child: Text(
                          'No contact requests',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      )
                    : ListView.builder(
                        controller: scrollController,
                        itemCount: provider.contactRequests.length,
                        itemBuilder: (context, index) {
                          final request = provider.contactRequests[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: request.isRead
                                    ? Colors.grey[300]
                                    : Colors.blue[100],
                                child: Icon(
                                  Icons.person,
                                  color: request.isRead
                                      ? Colors.grey[600]
                                      : Colors.blue[700],
                                ),
                              ),
                              title: Text(
                                request.requesterName,
                                style: TextStyle(
                                  fontWeight: request.isRead
                                      ? FontWeight.normal
                                      : FontWeight.bold,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'About: ${request.itemTitle}',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                  Text(
                                    request.message,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                              trailing: !request.isRead
                                  ? Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: Colors.blue,
                                        shape: BoxShape.circle,
                                      ),
                                    )
                                  : null,
                              onTap: () {
                                provider.markRequestAsRead(request.id);
                                _showContactRequestDetail(request);
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showContactRequestDetail(ContactRequest request) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(request.requesterName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'About: ${request.itemTitle}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(request.message),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Contact Info:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('Requester ID: ${request.requesterId}'),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showAddItemDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Report Item',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[800],
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  // Navigate to report lost item screen
                },
                icon: const Icon(Icons.cancel),
                label: const Text('Report Lost Item'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[600],
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  // Navigate to report found item screen
                },
                icon: const Icon(Icons.check_circle),
                label:const Text('Report Found Item'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[600],
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
