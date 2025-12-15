class LostFoundItem {
  final String id;
  final String title;
  final String description;
  final String category;
  final String location;
  final DateTime dateReported;
  final String reportedBy;
  final String reportedById;
  final String? imageUrl;
  final String status;
  final String? contactInfo;
  
  // NEW: Contact tracking fields
  final String? phoneNumber;
  final String? email;
  final List<String> contactedBy; // User IDs who contacted
  final int contactCount;

  LostFoundItem({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.dateReported,
    required this.reportedBy,
    required this.reportedById,
    this.imageUrl,
    this.status = 'active',
    this.contactInfo,
    this.phoneNumber,
    this.email,
    this.contactedBy = const [],
    this.contactCount = 0,
  });

  factory LostFoundItem.fromMap(Map<String, dynamic> map, String documentId) {
    return LostFoundItem(
      id: documentId,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      category: map['category'] as String? ?? '',
      location: map['location'] as String? ?? '',
      dateReported: map['dateReported'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['dateReported'] as int)
          : DateTime.now(),
      reportedBy: map['reportedBy'] as String? ?? '',
      reportedById: map['reportedById'] as String? ?? '',
      imageUrl: map['imageUrl'] as String?,
      status: map['status'] as String? ?? 'active',
      contactInfo: map['contactInfo'] as String?,
      phoneNumber: map['phoneNumber'] as String?,
      email: map['email'] as String?,
      contactedBy: List<String>.from(map['contactedBy'] ?? []),
      contactCount: map['contactCount'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'location': location,
      'dateReported': dateReported.millisecondsSinceEpoch,
      'reportedBy': reportedBy,
      'reportedById': reportedById,
      if (imageUrl != null) 'imageUrl': imageUrl,
      'status': status,
      if (contactInfo != null) 'contactInfo': contactInfo,
      if (phoneNumber != null) 'phoneNumber': phoneNumber,
      if (email != null) 'email': email,
      'contactedBy': contactedBy,
      'contactCount': contactCount,
    };
  }

  LostFoundItem copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? location,
    DateTime? dateReported,
    String? reportedBy,
    String? reportedById,
    String? imageUrl,
    String? status,
    String? contactInfo,
    String? phoneNumber,
    String? email,
    List<String>? contactedBy,
    int? contactCount,
  }) {
    return LostFoundItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      location: location ?? this.location,
      dateReported: dateReported ?? this.dateReported,
      reportedBy: reportedBy ?? this.reportedBy,
      reportedById: reportedById ?? this.reportedById,
      imageUrl: imageUrl ?? this.imageUrl,
      status: status ?? this.status,
      contactInfo: contactInfo ?? this.contactInfo,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      contactedBy: contactedBy ?? this.contactedBy,
      contactCount: contactCount ?? this.contactCount,
    );
  }

  String get formattedDate {
    final now = DateTime.now();
    final difference = now.difference(dateReported);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        return '${difference.inMinutes} minutes ago';
      }
      return '${difference.inHours} hours ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${dateReported.day}/${dateReported.month}/${dateReported.year}';
    }
  }

  static List<String> get categories => [
        'Electronics',
        'Bags & Wallets',
        'Books & Stationery',
        'Clothing',
        'Keys',
        'ID Cards',
        'Jewelry',
        'Sports Equipment',
        'Other',
      ];
}

// NEW: Contact request model
class ContactRequest {
  final String id;
  final String itemId;
  final String itemTitle;
  final String requesterId;
  final String requesterName;
  final String ownerId;
  final String ownerName;
  final String message;
  final DateTime timestamp;
  final bool isRead;

  ContactRequest({
    required this.id,
    required this.itemId,
    required this.itemTitle,
    required this.requesterId,
    required this.requesterName,
    required this.ownerId,
    required this.ownerName,
    required this.message,
    required this.timestamp,
    this.isRead = false,
  });

  factory ContactRequest.fromMap(Map<String, dynamic> map) {
    return ContactRequest(
      id: map['id'] as String,
      itemId: map['itemId'] as String,
      itemTitle: map['itemTitle'] as String,
      requesterId: map['requesterId'] as String,
      requesterName: map['requesterName'] as String,
      ownerId: map['ownerId'] as String,
      ownerName: map['ownerName'] as String,
      message: map['message'] as String,
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int),
      isRead: map['isRead'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'itemId': itemId,
      'itemTitle': itemTitle,
      'requesterId': requesterId,
      'requesterName': requesterName,
      'ownerId': ownerId,
      'ownerName': ownerName,
      'message': message,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'isRead': isRead,
    };
  }
}