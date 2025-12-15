import 'package:flutter/material.dart';
import '../models/past_paper_model.dart';

class PastPaperCard extends StatelessWidget {
  final PastPaper paper;
  final VoidCallback? onTap;
  final VoidCallback? onBookmark;
  final VoidCallback? onDownload;
  final bool isBookmarked;

  const PastPaperCard({
    super.key,
    required this.paper,
    this.onTap,
    this.onBookmark,
    this.onDownload,
    this.isBookmarked = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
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
                    padding: EdgeInsets.zero,
                  ),
                  const Spacer(),
                  if (onBookmark != null)
                    IconButton(
                      icon: Icon(
                        isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                        color: isBookmarked ? Colors.blue[700] : Colors.grey[600],
                      ),
                      onPressed: onBookmark,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Title
              Text(
                paper.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              
              // Course Name
              Text(
                paper.courseName,
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 8),
              
              // Rating Row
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
              
              // Info Row
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 14, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    '${paper.semester} - ${paper.year}',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                  const SizedBox(width: 12),
                  Icon(Icons.school, size: 14, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      paper.department,
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              
              // Upload Info
              Text(
                'Uploaded ${paper.formattedDate} by ${paper.uploadedBy}',
                style: TextStyle(color: Colors.grey[500], fontSize: 11),
              ),
              
              // Download Button (if callback provided)
              if (onDownload != null) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onDownload,
                    icon: const Icon(Icons.download, size: 18),
                    label: const Text('Download'),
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
}