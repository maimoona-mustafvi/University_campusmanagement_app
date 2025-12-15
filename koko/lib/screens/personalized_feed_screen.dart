import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/recommendation_provider.dart';
import '../models/recommendation_model.dart' hide Announcement;
import '../models/RecommendationAnnouncement.dart';

class PersonalizedFeedScreen extends StatefulWidget {
  final StudentProfile profile;

  const PersonalizedFeedScreen({super.key, required this.profile});

  @override
  State<PersonalizedFeedScreen> createState() => _PersonalizedFeedScreenState();
}

class _PersonalizedFeedScreenState extends State<PersonalizedFeedScreen>
    with SingleTickerProviderStateMixin {
  bool _isLoading = true;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadRecommendations();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadRecommendations() async {
    final provider = Provider.of<RecommendationProvider>(context, listen: false);
    await provider.loadData();
    await provider.generateRecommendations(widget.profile);
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B1F2A),
        title: const Text("Your Personalized Feed"),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => _showPreferencesDialog(),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.blueAccent,
          tabs: const [
            Tab(text: "For You"),
            Tab(text: "Events"),
            Tab(text: "Societies"),
            Tab(text: "Trending"),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadRecommendations,
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildForYouTab(),
                  _buildEventsTab(),
                  _buildSocietiesTab(),
                  _buildTrendingTab(),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _loadRecommendations,
        icon: const Icon(Icons.refresh),
        label: const Text("Refresh"),
        backgroundColor: Colors.blueAccent,
      ),
    );
  }

  // =========================
  // For You Tab
  // =========================
  Widget _buildForYouTab() {
    return Consumer<RecommendationProvider>(
      builder: (context, provider, child) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildUserProfileCard(provider),
            const SizedBox(height: 20),
            _buildSectionHeader("Announcements for You", Icons.campaign),
            ...provider.recommendedAnnouncements.take(5).map(
                  (announcement) => _buildAnnouncementCard(announcement, provider),
                ),
            const SizedBox(height: 20),
            _buildSectionHeader("Recommended Events", Icons.event),
            ...provider.recommendedEvents.take(5).map(
                  (event) => _buildEventCard(event, provider, showScore: true),
                ),
          ],
        );
      },
    );
  }

  // =========================
  // Events Tab
  // =========================
  Widget _buildEventsTab() {
    return Consumer<RecommendationProvider>(
      builder: (context, provider, child) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (provider.collaborativeEvents.isNotEmpty) ...[
              _buildSectionHeader("Students Like You Also Attended", Icons.people),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Text(
                  "Based on collaborative filtering from similar students",
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
              ...provider.collaborativeEvents.map(
                (event) => _buildEventCard(event, provider, highlight: true),
              ),
              const SizedBox(height: 20),
            ],
            _buildSectionHeader("All Recommended Events", Icons.stars),
            ...provider.recommendedEvents.map(
              (event) => _buildEventCard(event, provider),
            ),
          ],
        );
      },
    );
  }

  // =========================
  // Societies Tab
  // =========================
  Widget _buildSocietiesTab() {
    return Consumer<RecommendationProvider>(
      builder: (context, provider, child) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildSectionHeader("Suggested Societies", Icons.groups),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Text(
                "Based on your interests and department",
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ),
            ...provider.suggestedSocieties.map(
              (society) => _buildSocietyCard(society),
            ),
          ],
        );
      },
    );
  }

  // =========================
  // Trending Tab
  // =========================
  Widget _buildTrendingTab() {
    return Consumer<RecommendationProvider>(
      builder: (context, provider, child) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildSectionHeader("Trending Events", Icons.trending_up),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Text(
                "Most popular events across campus",
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ),
            ...provider.trendingEvents.map(
              (event) => _buildEventCard(event, provider, showPopularity: true),
            ),
          ],
        );
      },
    );
  }

  // =========================
  // User Profile Card
  // =========================
  Widget _buildUserProfileCard(RecommendationProvider provider) {
    return Card(
      color: const Color(0xFF1B1F2A),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.blueAccent,
                  child: Text(
                    widget.profile.name[0].toUpperCase(),
                    style: const TextStyle(fontSize: 24, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.profile.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        widget.profile.department,
                        style: const TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              "Your Interests",
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.profile.interests.map((interest) {
                return Chip(
                  label: Text(interest),
                  backgroundColor: Colors.blueAccent.withOpacity(0.3),
                  labelStyle: const TextStyle(color: Colors.white),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            Text(
              "${widget.profile.attendedEvents.length} events attended",
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  // =========================
  // Announcement Card
  // =========================
  Widget _buildAnnouncementCard(
    Announcement announcement,
    RecommendationProvider provider,
  ) {
    return Card(
      color: const Color(0xFF1B1F2A),
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          provider.trackEngagement(announcement.id, 'announcement', 1.0);
          _showAnnouncementDetails(announcement);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.blueAccent.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      announcement.department ?? 'General',
                      style: const TextStyle(color: Colors.blueAccent, fontSize: 12),
                    ),
                  ),
                  const Spacer(),
                  const Icon(Icons.campaign, color: Colors.orange, size: 20),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                announcement.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                announcement.content,
                style: const TextStyle(color: Colors.grey, fontSize: 14),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (announcement.tags.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 4,
                  children: announcement.tags.take(3).map((tag) {
                    return Chip(
                      label: Text(tag, style: const TextStyle(fontSize: 10)),
                      backgroundColor: Colors.grey[800],
                      labelStyle: const TextStyle(color: Colors.white70),
                      visualDensity: VisualDensity.compact,
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // =========================
  // Event Card
  // =========================
  Widget _buildEventCard(
    Event event,
    RecommendationProvider provider, {
    bool highlight = false,
    bool showScore = false,
    bool showPopularity = false,
  }) {
    return Card(
      color: highlight
          ? const Color(0xFF2D3748)
          : const Color(0xFF1B1F2A),
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: highlight ? 6 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: highlight
            ? const BorderSide(color: Colors.blueAccent, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: () {
          provider.trackEngagement(event.id, 'event', 2.0);
          _showEventDetails(event, provider);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      event.department,
                      style: const TextStyle(color: Colors.green, fontSize: 12),
                    ),
                  ),
                  const Spacer(),
                  if (highlight)
                    const Icon(Icons.star, color: Colors.amber, size: 20),
                  if (showPopularity)
                    Row(
                      children: [
                        const Icon(Icons.trending_up, color: Colors.orange, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          '${event.popularity}',
                          style: const TextStyle(color: Colors.orange, fontSize: 12),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                event.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                event.description,
                style: const TextStyle(color: Colors.grey, fontSize: 14),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.calendar_today, color: Colors.blueAccent, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    _formatDate(event.date),
                    style: const TextStyle(color: Colors.blueAccent, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 4,
                children: event.tags.take(3).map((tag) {
                  return Chip(
                    label: Text(tag, style: const TextStyle(fontSize: 10)),
                    backgroundColor: Colors.grey[800],
                    labelStyle: const TextStyle(color: Colors.white70),
                    visualDensity: VisualDensity.compact,
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================
  // Society Card
  // =========================
  Widget _buildSocietyCard(String society) {
    return Card(
      color: const Color(0xFF1B1F2A),
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Colors.purpleAccent,
          child: Icon(Icons.groups, color: Colors.white),
        ),
        title: Text(
          society,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        subtitle: const Text(
          "Recommended based on your interests",
          style: TextStyle(color: Colors.grey, fontSize: 12),
        ),
        trailing: ElevatedButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Joined $society!')),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blueAccent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          child: const Text("Join"),
        ),
      ),
    );
  }

  // =========================
  // Section Header
  // =========================
  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: Colors.blueAccent, size: 24),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // =========================
  // Dialogs
  // =========================
  void _showAnnouncementDetails(Announcement announcement) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1B1F2A),
        title: Text(announcement.title, style: const TextStyle(color: Colors.white)),
        content: Text(announcement.content, style: const TextStyle(color: Colors.grey)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  void _showEventDetails(Event event, RecommendationProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1B1F2A),
        title: Text(event.title, style: const TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(event.description, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            Text('Date: ${_formatDate(event.date)}', style: const TextStyle(color: Colors.white70)),
            Text('Department: ${event.department}', style: const TextStyle(color: Colors.white70)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close"),
          ),
          ElevatedButton(
            onPressed: () {
              provider.markEventAttended(event.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Event marked as attended!')),
              );
            },
            child: const Text("Mark Attended"),
          ),
        ],
      ),
    );
  }

  void _showPreferencesDialog() {
    // TODO: Implement preferences editing
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1B1F2A),
        title: const Text("Update Preferences", style: TextStyle(color: Colors.white)),
        content: const Text(
          "Update your interests and preferences to get better recommendations.",
          style: TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  // =========================
  // Helpers
  // =========================
  String _formatDate(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}