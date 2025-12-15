class MarketplaceItem {
  final String id;
  final String title;
  final String description;
  final double price;
  final String category;
  final String sellerId;
  final String sellerName;
  final String? imageUrl;
  final DateTime datePosted;
  final bool isSold;
  final String? contactInfo;
  final String condition; // 'new', 'like-new', 'good', 'fair', 'poor'

  MarketplaceItem({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.category,
    required this.sellerId,
    required this.sellerName,
    this.imageUrl,
    required this.datePosted,
    this.isSold = false,
    this.contactInfo,
    this.condition = 'good',
  });

  // Factory constructor from Firestore Map
  factory MarketplaceItem.fromMap(Map<String, dynamic> map, String documentId) {
    return MarketplaceItem(
      id: documentId,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      category: map['category'] as String? ?? '',
      sellerId: map['sellerId'] as String? ?? '',
      sellerName: map['sellerName'] as String? ?? 'Unknown',
      imageUrl: map['imageUrl'] as String?,
      datePosted: map['datePosted'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['datePosted'] as int)
          : DateTime.now(),
      isSold: map['isSold'] as bool? ?? false,
      contactInfo: map['contactInfo'] as String?,
      condition: map['condition'] as String? ?? 'good',
    );
  }

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'price': price,
      'category': category,
      'sellerId': sellerId,
      'sellerName': sellerName,
      if (imageUrl != null) 'imageUrl': imageUrl,
      'datePosted': datePosted.millisecondsSinceEpoch,
      'isSold': isSold,
      if (contactInfo != null) 'contactInfo': contactInfo,
      'condition': condition,
    };
  }

  // Factory constructor from JSON
  factory MarketplaceItem.fromJson(Map<String, dynamic> json) {
    return MarketplaceItem(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      category: json['category'] as String,
      sellerId: json['sellerId'] as String,
      sellerName: json['sellerName'] as String,
      imageUrl: json['imageUrl'] as String?,
      datePosted: DateTime.parse(json['datePosted'] as String),
      isSold: json['isSold'] as bool? ?? false,
      contactInfo: json['contactInfo'] as String?,
      condition: json['condition'] as String? ?? 'good',
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'price': price,
      'category': category,
      'sellerId': sellerId,
      'sellerName': sellerName,
      if (imageUrl != null) 'imageUrl': imageUrl,
      'datePosted': datePosted.toIso8601String(),
      'isSold': isSold,
      if (contactInfo != null) 'contactInfo': contactInfo,
      'condition': condition,
    };
  }

  // CopyWith method
  MarketplaceItem copyWith({
    String? id,
    String? title,
    String? description,
    double? price,
    String? category,
    String? sellerId,
    String? sellerName,
    String? imageUrl,
    DateTime? datePosted,
    bool? isSold,
    String? contactInfo,
    String? condition,
  }) {
    return MarketplaceItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      category: category ?? this.category,
      sellerId: sellerId ?? this.sellerId,
      sellerName: sellerName ?? this.sellerName,
      imageUrl: imageUrl ?? this.imageUrl,
      datePosted: datePosted ?? this.datePosted,
      isSold: isSold ?? this.isSold,
      contactInfo: contactInfo ?? this.contactInfo,
      condition: condition ?? this.condition,
    );
  }

  // Helper method to get formatted price
  String get formattedPrice => 'PKR ${price.toStringAsFixed(0)}';

  // Helper method to get formatted date
  String get formattedDate {
    final now = DateTime.now();
    final difference = now.difference(datePosted);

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
      return '${datePosted.day}/${datePosted.month}/${datePosted.year}';
    }
  }

  // Common categories for marketplace
  static List<String> get categories => [
        'Books',
        'Electronics',
        'Furniture',
        'Clothing',
        'Sports Equipment',
        'Lab Equipment',
        'Study Materials',
        'Other',
      ];

  // Common conditions
  static List<String> get conditions => [
        'new',
        'like-new',
        'good',
        'fair',
        'poor',
      ];
}