import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:zaweyetna_app/features/study_files/data/model/study_file.dart';
import 'package:zaweyetna_app/features/study_files/presentation/providers/study_files_view_model.dart';

class StudyFilesScreen extends StatefulWidget {
  const StudyFilesScreen({super.key});

  @override
  State<StudyFilesScreen> createState() =>
      _StudyFilesScreenState();
}

class _StudyFilesScreenState extends State<StudyFilesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final viewModel = Provider.of<StudyFilesViewModel>(
        context,
        listen: false,
      );
      if (viewModel.studyFiles.isEmpty) {
        viewModel.fetchStudyFiles();
      }
    });
  }

  Future<void> _refreshFiles() {
    return Provider.of<StudyFilesViewModel>(
      context,
      listen: false,
    ).fetchStudyFiles();
  }

  IconData _getFileIcon(String fileType) {
    switch (fileType.toLowerCase()) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'ppt':
      case 'pptx':
        return Icons.slideshow;
      case 'xls':
      case 'xlsx':
        return Icons.table_chart;
      case 'zip':
      case 'rar':
        return Icons.folder_zip;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Icons.image;
      default:
        return Icons.insert_drive_file;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الملفات الدراسية'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed:
                () => Navigator.of(
                  context,
                ).pushNamed('/upload_file'),
          ),
        ],
      ),
      body: Consumer<StudyFilesViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading &&
              viewModel.studyFiles.isEmpty) {
            return _buildShimmerList();
          }
          if (viewModel.errorMessage != null &&
              viewModel.studyFiles.isEmpty) {
            return Center(
              child: Text('خطأ: ${viewModel.errorMessage}'),
            );
          }
          if (viewModel.studyFiles.isEmpty) {
            return const Center(
              child: Text(
                'لا توجد ملفات حالياً. كن أول من يرفع ملفاً!',
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: _refreshFiles,
            child: ListView.builder(
              padding: const EdgeInsets.all(12.0),
              itemCount: viewModel.studyFiles.length,
              itemBuilder: (context, index) {
                final file = viewModel.studyFiles[index];
                return _buildFileCard(file, context);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildFileCard(StudyFile file, BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          radius: 25,
          backgroundColor: colorScheme.primary.withOpacity(0.1),
          child: Icon(
            _getFileIcon(file.fileType),
            color: colorScheme.primary,
          ),
        ),
        title: Text(
          file.title,
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          'بواسطة ${file.userName} • ${file.course ?? 'عام'}',
          style: textTheme.bodySmall,
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.download_for_offline_outlined,
              color: Colors.grey,
            ),
            Text(
              '${file.downloadsCount}',
              style: textTheme.bodySmall,
            ),
          ],
        ),
        onTap: () {
          /* Add download logic */
        },
      ),
    );
  }

  Widget _buildShimmerList() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: ListView.builder(
        padding: const EdgeInsets.all(12.0),
        itemCount: 8,
        itemBuilder:
            (_, __) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: const CircleAvatar(radius: 25),
                title: Container(
                  height: 16,
                  width: 200,
                  color: Colors.white,
                ),
                subtitle: Container(
                  height: 12,
                  width: 150,
                  color: Colors.white,
                ),
              ),
            ),
      ),
    );
  }
}
