import 'package:flutter/material.dart';
import '../models/lost_found_model.dart';
import '../providers/lost_found_provider.dart';

/// =====================
/// SEARCH & CATEGORY WIDGET
/// =====================
class LostFoundSearchCategory extends StatelessWidget {
  final String searchQuery;
  final String selectedCategory;
  final Function(String) onSearchChanged;
  final Function(String) onCategorySelected;

  const LostFoundSearchCategory({
    super.key,
    required this.searchQuery,
    required this.selectedCategory,
    required this.onSearchChanged,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        children: [
          TextField(
            onChanged: onSearchChanged,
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
                ...LostFoundItem.categories.map((cat) => _buildCategoryChip(cat)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String category) {
    final isSelected = selectedCategory == category;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: FilterChip(
        label: Text(category),
        selected: isSelected,
        backgroundColor: Colors.blue[50],
        selectedColor: Colors.blue[700],
        labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.blue[700]),
        onSelected: (selected) => onCategorySelected(selected ? category : 'All'),
      ),
    );
  }
}

/// =====================
/// ITEM CARD WIDGET
/// =====================
class LostFoundItemCard extends StatelessWidget {
  final LostFoundItem item;
  final bool isLost;
  final LostFoundProvider provider;

  const LostFoundItemCard({
    super.key,
    required this.item,
    required this.isLost,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    final isOwner = item.reportedById == provider.userId;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showItemDetails(context, item, isLost, provider),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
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
                        Text(item.title,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
                        Text(item.category,
                            style: TextStyle(color: Colors.grey[600], fontSize: 12)),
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
              Text(item.description,
                  maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey[700])),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.location_on, size: 14, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(item.location,
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                        overflow: TextOverflow.ellipsis),
                  ),
                  if (item.contactCount > 0) ...[
                    const SizedBox(width: 12),
                    Icon(Icons.contact_mail, size: 14, color: Colors.blue[600]),
                    const SizedBox(width: 4),
                    Text('${item.contactCount}', style: TextStyle(color: Colors.blue[600], fontSize: 12)),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text('Reported ${item.formattedDate} by ${item.reportedBy}',
                  style: TextStyle(fontSize: 11, color: Colors.grey[500])),
              const SizedBox(height: 12),
              if (!isOwner && item.status == 'active')
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _showContactDialog(context, item, isLost, provider),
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
          ),
        ),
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

  /// =====================
  /// ITEM DETAILS MODAL
  /// =====================
  void _showItemDetails(BuildContext context, LostFoundItem item, bool isLost, LostFoundProvider provider) {
    final isOwner = item.reportedById == provider.userId;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) => ListView(
            controller: scrollController,
            padding: const EdgeInsets.all(24),
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: isLost ? Colors.red[100] : Colors.green[100],
                    child: Icon(isLost ? Icons.cancel : Icons.check_circle,
                        color: isLost ? Colors.red[700] : Colors.green[700]),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.title,
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        Text(item.category, style: TextStyle(color: Colors.grey[600])),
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
                    _showContactDialog(context, item, isLost, provider);
                  },
                  icon: const Icon(Icons.contact_mail),
                  label: const Text('Contact Owner'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[700],
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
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
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value, style: TextStyle(color: Colors.grey[700]))),
        ],
      ),
    );
  }

  /// =====================
  /// CONTACT OWNER DIALOG
  /// =====================
  void _showContactDialog(BuildContext context, LostFoundItem item, bool isLost, LostFoundProvider provider) {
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
          children: [
            Text('Send a message to ${item.reportedBy}:', style: TextStyle(color: Colors.grey[700])),
            const SizedBox(height: 16),
            TextField(
              controller: messageController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Type your message...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final message = messageController.text.trim();
              if (message.isEmpty) return;

              final success = await provider.contactOwner(item: item, message: message, isLost: isLost);

              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(success ? 'Contact request sent!' : 'Failed to send request'),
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
}
