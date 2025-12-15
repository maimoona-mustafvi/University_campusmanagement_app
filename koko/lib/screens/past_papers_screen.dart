import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../providers/past_papers_provider.dart';
import '../models/past_paper_model.dart';

class PastPapersScreen extends StatefulWidget {
  const PastPapersScreen({super.key});

  @override
  State<PastPapersScreen> createState() => _PastPapersScreenState();
}

class _PastPapersScreenState extends State<PastPapersScreen>
    with SingleTickerProviderStateMixin {
  String _selectedDepartment = 'All';
  String _selectedExamType = 'All';
  String _searchQuery = '';
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PastPapersProvider>().loadPapers();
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
          'Past Papers',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue[700],
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () => _showSearchDialog(context),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'All Papers'),
            Tab(text: 'Bookmarks'),
            Tab(text: 'History'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAllPapersTab(),
          _buildBookmarksTab(),
          _buildHistoryTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showUploadDialog(context),
        backgroundColor: Colors.blue[700],
        icon: const Icon(Icons.upload_file, color: Colors.white),
        label: const Text(
          'Upload Paper',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildAllPapersTab() {
    return Consumer<PastPapersProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return Center(
            child: CircularProgressIndicator(color: Colors.blue[700]),
          );
        }

        if (provider.errorMessage != null) {
          return _buildErrorState(provider);
        }

        var filteredPapers = provider.papers;
        if (_selectedDepartment != 'All') {
          filteredPapers = provider.filterByDepartment(_selectedDepartment);
        }
        if (_selectedExamType != 'All') {
          filteredPapers = provider.filterByExamType(_selectedExamType);
        }
        if (_searchQuery.isNotEmpty) {
          filteredPapers = provider.searchPapers(_searchQuery);
        }

        if (filteredPapers.isEmpty) {
          return _buildEmptyState();
        }

        return Column(
          children: [
            _buildFiltersSection(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => provider.loadPapers(),
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredPapers.length,
                  itemBuilder: (context, index) {
                    return _buildPaperCard(filteredPapers[index], provider);
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBookmarksTab() {
    return Consumer<PastPapersProvider>(
      builder: (context, provider, child) {
        if (provider.bookmarkedPapers.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.bookmark_border, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No bookmarked papers',
                  style: TextStyle(color: Colors.grey[600], fontSize: 16),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: provider.bookmarkedPapers.length,
          itemBuilder: (context, index) {
            return _buildPaperCard(provider.bookmarkedPapers[index], provider);
          },
        );
      },
    );
  }

  Widget _buildHistoryTab() {
    return Consumer<PastPapersProvider>(
      builder: (context, provider, child) {
        if (provider.downloadHistory.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.history, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No download history',
                  style: TextStyle(color: Colors.grey[600], fontSize: 16),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: provider.downloadHistory.length,
          itemBuilder: (context, index) {
            final history = provider.downloadHistory[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Icon(Icons.download_done, color: Colors.green[700]),
                title: Text(history.paperTitle),
                subtitle: Text(
                  '${history.courseCode} • Downloaded ${_formatDate(history.downloadedAt)}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                trailing: Icon(Icons.chevron_right, color: Colors.grey[400]),
                onTap: () {
                  final paper = provider.papers.firstWhere(
                    (p) => p.id == history.paperId,
                    orElse: () => provider.papers.first,
                  );
                  _showPaperDetails(paper, provider);
                },
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFiltersSection() {
    return Container(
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
              hintText: 'Search by course code or name...',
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
                _buildFilterChip('All Departments', 'All', true),
                ...PastPaper.departments.map(
                  (dept) => _buildFilterChip(dept, dept, true),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('All Types', 'All', false),
                ...PastPaper.examTypes.map(
                  (type) => _buildFilterChip(
                    type.toUpperCase(),
                    type,
                    false,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value, bool isDepartment) {
    final isSelected = isDepartment
        ? _selectedDepartment == value
        : _selectedExamType == value;

    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        backgroundColor: Colors.blue[50],
        selectedColor: Colors.blue[700],
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.blue[700],
          fontSize: 12,
        ),
        onSelected: (selected) {
          setState(() {
            if (isDepartment) {
              _selectedDepartment = selected ? value : 'All';
            } else {
              _selectedExamType = selected ? value : 'All';
            }
          });
        },
      ),
    );
  }

  Widget _buildPaperCard(PastPaper paper, PastPapersProvider provider) {
    final isBookmarked = provider.isBookmarked(paper.id);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showPaperDetails(paper, provider),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue[700],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      paper.courseCode,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Chip(
                    label: Text(
                      paper.examType.toUpperCase(),
                      style: const TextStyle(fontSize: 10),
                    ),
                    backgroundColor: _getExamTypeColor(paper.examType),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(
                      isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                      color: isBookmarked ? Colors.blue[700] : Colors.grey[600],
                    ),
                    onPressed: () => provider.toggleBookmark(paper.id),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                paper.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                paper.courseName,
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _buildRatingStars(paper.averageRating),
                  const SizedBox(width: 4),
                  Text(
                    '${paper.averageRating.toStringAsFixed(1)} (${paper.totalRatings})',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                  const Spacer(),
                  Icon(Icons.download, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    '${paper.downloads}',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 14, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    '${paper.semester} - ${paper.year}',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Uploaded ${paper.formattedDate} by ${paper.uploadedBy}',
                style: TextStyle(color: Colors.grey[500], fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRatingStars(double rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        if (index < rating.floor()) {
          return Icon(Icons.star, size: 16, color: Colors.amber[700]);
        } else if (index < rating) {
          return Icon(Icons.star_half, size: 16, color: Colors.amber[700]);
        } else {
          return Icon(Icons.star_border, size: 16, color: Colors.grey[400]);
        }
      }),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.description_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No past papers found',
            style: TextStyle(color: Colors.grey[600], fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            'Try adjusting your filters',
            style: TextStyle(color: Colors.grey[500], fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(PastPapersProvider provider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
          const SizedBox(height: 16),
          Text(
            provider.errorMessage!,
            style: TextStyle(color: Colors.red[600]),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => provider.loadPapers(),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Color _getExamTypeColor(String examType) {
    switch (examType.toLowerCase()) {
      case 'final':
        return Colors.red[100]!;
      case 'midterm':
        return Colors.orange[100]!;
      case 'quiz':
        return Colors.green[100]!;
      case 'assignment':
        return Colors.purple[100]!;
      default:
        return Colors.grey[200]!;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    
    if (diff.inDays == 0) {
      if (diff.inHours == 0) {
        return '${diff.inMinutes}m ago';
      }
      return '${diff.inHours}h ago';
    } else if (diff.inDays < 30) {
      return '${diff.inDays}d ago';
    }
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showSearchDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Search Papers'),
        content: TextField(
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Enter course code or name',
          ),
          onChanged: (value) {
            setState(() {
              _searchQuery = value;
            });
          },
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

  void _showPaperDetails(PastPaper paper, PastPapersProvider provider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        minChildSize: 0.5,
        maxChildSize: 0.95,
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
              Text(
                paper.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _buildDetailRow(Icons.book, 'Course', paper.courseName),
              _buildDetailRow(Icons.tag, 'Code', paper.courseCode),
              _buildDetailRow(Icons.school, 'Department', paper.department),
              _buildDetailRow(Icons.calendar_today, 'Semester', paper.semester),
              _buildDetailRow(Icons.date_range, 'Year', paper.year),
              _buildDetailRow(Icons.assignment, 'Type', paper.examType),
              _buildDetailRow(Icons.person, 'Uploaded by', paper.uploadedBy),
              _buildDetailRow(Icons.download, 'Downloads', '${paper.downloads}'),
              const SizedBox(height: 16),
              Row(
                children: [
                  _buildRatingStars(paper.averageRating),
                  const SizedBox(width: 8),
                  Text(
                    '${paper.averageRating.toStringAsFixed(1)} (${paper.totalRatings} ratings)',
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () async {
                  final success = await provider.downloadPaper(paper);
                  if (success && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Downloaded successfully!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                    Navigator.pop(context);
                  }
                },
                icon: const Icon(Icons.download),
                label: const Text('Download Paper'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[700],
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  _showRatingDialog(paper, provider);
                },
                icon: const Icon(Icons.star_rate),
                label: const Text('Rate this Paper'),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.blue[700]!),
                  foregroundColor: Colors.blue[700],
                  minimumSize: const Size(double.infinity, 50),
                ),
              ),
              if (paper.reviews.isNotEmpty) ...[
                const SizedBox(height: 24),
                const Text(
                  'Reviews',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ...paper.reviews.take(3).map((review) => _buildReviewCard(review)),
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

  Widget _buildReviewCard(PaperReview review) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  review.userName,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                _buildRatingStars(review.rating),
              ],
            ),
            if (review.comment != null) ...[
              const SizedBox(height: 8),
              Text(
                review.comment!,
                style: TextStyle(color: Colors.grey[700]),
              ),
            ],
            const SizedBox(height: 4),
            Text(
              _formatDate(review.createdAt),
              style: TextStyle(color: Colors.grey[500], fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  void _showRatingDialog(PastPaper paper, PastPapersProvider provider) {
    double rating = provider.getUserRating(paper.id) ?? 0;
    final commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Rate this Paper'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return IconButton(
                    icon: Icon(
                      index < rating ? Icons.star : Icons.star_border,
                      color: Colors.amber[700],
                      size: 32,
                    ),
                    onPressed: () {
                      setDialogState(() {
                        rating = (index + 1).toDouble();
                      });
                    },
                  );
                }),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: commentController,
                decoration: const InputDecoration(
                  hintText: 'Write a review (optional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: rating > 0
                  ? () async {
                      final comment = commentController.text.trim();
                      final success = await provider.addReview(
                        paper.id,
                        rating,
                        comment.isEmpty ? null : comment,
                      );
                      
                      if (success && context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Rating added successfully!'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    }
                  : null,
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }

  void _showUploadDialog(BuildContext context) {
    final provider = context.read<PastPapersProvider>();
    final titleController = TextEditingController();
    final courseCodeController = TextEditingController();
    final courseNameController = TextEditingController();
    String selectedDepartment = PastPaper.departments.first;
    String selectedExamType = PastPaper.examTypes.first;
    String selectedSemester = PastPaper.semesters.first;
    String selectedYear = DateTime.now().year.toString();
    String? selectedFileName;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 24,
            right: 24,
            top: 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Upload Past Paper',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[800],
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Paper Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: courseCodeController,
                        decoration: const InputDecoration(
                          labelText: 'Course Code',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: courseNameController,
                        decoration: const InputDecoration(
                          labelText: 'Course Name',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: selectedDepartment,
                  decoration: const InputDecoration(
                    labelText: 'Department',
                    border: OutlineInputBorder(),
                  ),
                  items: PastPaper.departments
                      .map((dept) => DropdownMenuItem(
                            value: dept,
                            child: Text(dept),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setSheetState(() {
                      selectedDepartment = value!;
                    });
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: selectedExamType,
                        decoration: const InputDecoration(
                          labelText: 'Exam Type',
                          border: OutlineInputBorder(),
                        ),
                        items: PastPaper.examTypes
                            .map((type) => DropdownMenuItem(
                                  value: type,
                                  child: Text(type.toUpperCase()),
                                ))
                            .toList(),
                        onChanged: (value) {
                          setSheetState(() {
                            selectedExamType = value!;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: selectedSemester,
                        decoration: const InputDecoration(
                          labelText: 'Semester',
                          border: OutlineInputBorder(),
                        ),
                        items: PastPaper.semesters
                            .map((sem) => DropdownMenuItem(
                                  value: sem,
                                  child: Text(sem),
                                ))
                            .toList(),
                        onChanged: (value) {
                          setSheetState(() {
                            selectedSemester = value!;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () async {
                    final result = await FilePicker.platform.pickFiles(
                      type: FileType.custom,
                      allowedExtensions: ['pdf'],
                    );
                    
                    if (result != null) {
                      setSheetState(() {
                        selectedFileName = result.files.first.name;
                      });
                    }
                  },
                  icon: const Icon(Icons.attach_file),
                  label: Text(selectedFileName ?? 'Select PDF File'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    if (titleController.text.isEmpty ||
                        courseCodeController.text.isEmpty ||
                        courseNameController.text.isEmpty ||
                        selectedFileName == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please fill all fields and select a file'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    final newPaper = PastPaper(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      title: titleController.text,
                      courseCode: courseCodeController.text.toUpperCase(),
                      courseName: courseNameController.text,
                      semester: selectedSemester,
                      year: selectedYear,
                      examType: selectedExamType,
                      uploadedDate: DateTime.now(),
                      uploadedBy: 'Current User',
                      uploadedById: provider.userId,
                      department: selectedDepartment,
                      pdfUrl: 'https://example.com/$selectedFileName',
                      tags: [],
                    );

                    provider.addPaper(newPaper);
                    Navigator.pop(context);

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Paper uploaded successfully!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  icon: const Icon(Icons.upload),
                  label: const Text('Upload'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[700],
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}