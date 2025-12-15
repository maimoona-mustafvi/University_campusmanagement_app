import 'package:flutter/material.dart';
import '../models/RecommendationAnnouncement.dart';
import '../widgets/announcements_card.dart';
import '../data/sample_data.dart'; // <-- Using your simulated data
import 'create_announcement_screen.dart';
import 'announcements_detail_screen.dart';

// REVERTED to standard StatefulWidget
class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  State<AnnouncementsScreen> createState() => AnnouncementsScreenState();
}

// REVERTED to standard State
class AnnouncementsScreenState extends State<AnnouncementsScreen> {
  // Local state variables for data management
  List<Announcement> _announcements = [];
  List<Announcement> _filteredAnnouncements = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState(); // Now correctly calls the super method
    _loadAnnouncements();
  }

  void _loadAnnouncements() {
    setState(() {
      _isLoading = true;
    });

    // Simulated data loading/API call replacement
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) { // Check if the widget is still in the tree
        setState(() {
          // Assuming SampleData has a method to fetch list of Announcement
          _announcements = SampleData.getAnnouncements(); 
          _filterAnnouncements(); // Initialize filtered list
          _isLoading = false;
        });
      }
    });
  }

  void _filterAnnouncements() {
    setState(() {
      _filteredAnnouncements = _announcements.where((announcement) {
        // NOTE: The model must have 'title', 'content', and 'category' fields.
        final matchesSearch = announcement.title
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()) ||
            announcement.content.toLowerCase().contains(_searchQuery.toLowerCase());
        final matchesCategory = _selectedCategory == 'All' ||
            announcement.category == _selectedCategory;
        return matchesSearch && matchesCategory;
      }).toList();
    });
  }

  void _addAnnouncement(Announcement announcement) {
    setState(() {
      _announcements.insert(0, announcement);
      _filterAnnouncements();
    });
  }

  void _deleteAnnouncement(String id) {
    setState(() {
      _announcements.removeWhere((announcement) => announcement.id == id);
      _filterAnnouncements();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(
        title: const Text(
          'Campus Announcements',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.blue[700],
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CreateAnnouncementScreen(
                    onAnnouncementCreated: _addAnnouncement,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and Filter Section
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              children: [
                // Search Bar
                Container(
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: TextField(
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                        _filterAnnouncements();
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Search announcements...',
                      prefixIcon: Icon(Icons.search, color: Colors.blue[700]),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Category Filter
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildCategoryChip('All'),
                      _buildCategoryChip('Academic'),
                      _buildCategoryChip('Event'),
                      _buildCategoryChip('Emergency'),
                      _buildCategoryChip('General'),
                      _buildCategoryChip('Sports'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Announcements List
          Expanded(
            child: _isLoading
                ? Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.blue[700]!),
                    ),
                  )
                : _filteredAnnouncements.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.announcement,
                              size: 64,
                              color: Colors.blue[300],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No announcements found',
                              style: TextStyle(
                                color: Colors.blue[600],
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () async {
                          _loadAnnouncements(); // Call the local loading method
                        },
                        backgroundColor: Colors.blue[700],
                        color: Colors.white,
                        child: ListView.builder(
                          itemCount: _filteredAnnouncements.length,
                          itemBuilder: (context, index) {
                            return AnnouncementCard(
                              announcement: _filteredAnnouncements[index],
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AnnouncementDetailScreen(
                                      announcement: _filteredAnnouncements[index],
                                      onDelete: _deleteAnnouncement,
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String category) {
    final isSelected = _selectedCategory == category;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: FilterChip(
        label: Text(
          category,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.blue[700],
          ),
        ),
        selected: isSelected,
        backgroundColor: Colors.blue[50],
        selectedColor: Colors.blue[700],
        onSelected: (selected) {
          setState(() {
            _selectedCategory = selected ? category : 'All';
            _filterAnnouncements();
          });
        },
      ),
    );
  }
}