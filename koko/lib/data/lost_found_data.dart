import '../models/lost_found_model.dart';

class LostFoundData {
  static List<LostFoundItem> getLostItems() {
    return [
      LostFoundItem(
        id: 'l1',
        title: 'Lost iPhone 13',
        description: 'Black iPhone 13 Pro lost near main library entrance. Has a blue protective case with campus sticker.',
        category: 'Electronics',
        location: 'Main Library',
        dateReported: DateTime.now().subtract(const Duration(hours: 3)),
        reportedBy: 'Ali Ahmed',
        reportedById: 'user_001',
        imageUrl: 'assets/images/iphone_lost.jpg',
        status: 'active',
        contactInfo: '+92-300-1234567',
      ),
      LostFoundItem(
        id: 'l2',
        title: 'Blue Backpack',
        description: 'Blue Nike backpack with CS department books inside. Lost in Computer Lab building.',
        category: 'Bags & Wallets',
        location: 'Computer Lab Building',
        dateReported: DateTime.now().subtract(const Duration(hours: 5)),
        reportedBy: 'Sara Khan',
        reportedById: 'user_002',
        imageUrl: 'assets/images/backpack_lost.jpg',
        status: 'active',
        contactInfo: '+92-300-7654321',
      ),
      LostFoundItem(
        id: 'l3',
        title: 'Student ID Card',
        description: 'Student ID card for Ahmad Hassan from Electrical Engineering department.',
        category: 'ID Cards',
        location: 'Engineering Block',
        dateReported: DateTime.now().subtract(const Duration(days: 1)),
        reportedBy: 'Ahmad Hassan',
        reportedById: 'user_003',
        status: 'active',
        contactInfo: '+92-300-9876543',
      ),
      LostFoundItem(
        id: 'l4',
        title: 'Silver Watch',
        description: 'Casio silver watch with leather strap. Lost in sports ground.',
        category: 'Jewelry',
        location: 'Sports Ground',
        dateReported: DateTime.now().subtract(const Duration(days: 2)),
        reportedBy: 'Usman Ali',
        reportedById: 'user_004',
        status: 'active',
        contactInfo: '+92-300-5556667',
      ),
      LostFoundItem(
        id: 'l5',
        title: 'Calculus Textbook',
        description: 'Calculus and Analytic Geometry textbook with notes inside. Name written on first page.',
        category: 'Books & Stationery',
        location: 'Math Department',
        dateReported: DateTime.now().subtract(const Duration(days: 3)),
        reportedBy: 'Fatima Malik',
        reportedById: 'user_005',
        status: 'active',
        contactInfo: '+92-300-1112223',
      ),
    ];
  }

  static List<LostFoundItem> getFoundItems() {
    return [
      LostFoundItem(
        id: 'f1',
        title: 'Found iPhone',
        description: 'Found black iPhone near main library entrance around 2 PM. Has a blue case.',
        category: 'Electronics',
        location: 'Main Library Entrance',
        dateReported: DateTime.now().subtract(const Duration(hours: 2)),
        reportedBy: 'Zainab Ahmed',
        reportedById: 'user_006',
        imageUrl: 'assets/images/iphone_found.webp',
        status: 'active',
        contactInfo: '+92-300-4445556',
      ),
      LostFoundItem(
        id: 'f2',
        title: 'Blue Nike Backpack',
        description: 'Found blue Nike backpack in cafeteria. Contains some textbooks.',
        category: 'Bags & Wallets',
        location: 'University Cafeteria',
        dateReported: DateTime.now().subtract(const Duration(hours: 4)),
        reportedBy: 'Hassan Raza',
        reportedById: 'user_007',
        imageUrl: 'assets/images/backpack_found.webp',
        status: 'active',
        contactInfo: '+92-300-7778889',
      ),
      LostFoundItem(
        id: 'f3',
        title: 'Set of Keys',
        description: 'Found a set of keys with a red keychain near the parking lot.',
        category: 'Keys',
        location: 'Main Parking Lot',
        dateReported: DateTime.now().subtract(const Duration(hours: 6)),
        reportedBy: 'Ayesha Tariq',
        reportedById: 'user_008',
        status: 'active',
        contactInfo: '+92-300-3334445',
      ),
      LostFoundItem(
        id: 'f4',
        title: 'Laptop Charger',
        description: 'Found Dell laptop charger in classroom 301. Black color, 65W.',
        category: 'Electronics',
        location: 'Classroom 301',
        dateReported: DateTime.now().subtract(const Duration(days: 1)),
        reportedBy: 'Bilal Sheikh',
        reportedById: 'user_009',
        status: 'active',
        contactInfo: '+92-300-6667778',
      ),
      LostFoundItem(
        id: 'f5',
        title: 'Red Wallet',
        description: 'Found red leather wallet near the food court. Contains some cards.',
        category: 'Bags & Wallets',
        location: 'Food Court',
        dateReported: DateTime.now().subtract(const Duration(days: 1, hours: 12)),
        reportedBy: 'Nida Malik',
        reportedById: 'user_010',
        status: 'active',
        contactInfo: '+92-300-9990001',
      ),
      LostFoundItem(
        id: 'f6',
        title: 'Sports Jersey',
        description: 'Found cricket jersey with number 7, blue and white color.',
        category: 'Sports Equipment',
        location: 'Sports Complex',
        dateReported: DateTime.now().subtract(const Duration(days: 2)),
        reportedBy: 'Imran Khan',
        reportedById: 'user_011',
        status: 'active',
        contactInfo: '+92-300-2223334',
      ),
    ];
  }

  // Get all items combined
  static List<LostFoundItem> getAllItems() {
    return [...getLostItems(), ...getFoundItems()];
  }

  // Get items by category
  static List<LostFoundItem> getItemsByCategory(String category, bool isLost) {
    final items = isLost ? getLostItems() : getFoundItems();
    if (category == 'All') return items;
    return items.where((item) => item.category == category).toList();
  }
}