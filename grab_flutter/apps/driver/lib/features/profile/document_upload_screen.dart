import 'package:flutter/material.dart';

class DocumentUploadScreen extends StatefulWidget {
  const DocumentUploadScreen({super.key});

  @override
  State<DocumentUploadScreen> createState() => _DocumentUploadScreenState();
}

class _DocumentUploadScreenState extends State<DocumentUploadScreen> {
  final _documents = [
    _DocumentItem(
      title: 'Driving License (Front)',
      subtitle: 'Clear photo of the front of your license',
      icon: Icons.badge_outlined,
      status: _DocUploadStatus.approved,
    ),
    _DocumentItem(
      title: 'Driving License (Back)',
      subtitle: 'Clear photo of the back of your license',
      icon: Icons.badge_outlined,
      status: _DocUploadStatus.approved,
    ),
    _DocumentItem(
      title: 'Vehicle Registration (VOC)',
      subtitle: 'Vehicle ownership certificate',
      icon: Icons.directions_car_outlined,
      status: _DocUploadStatus.approved,
    ),
    _DocumentItem(
      title: 'Vehicle Insurance',
      subtitle: 'Valid insurance policy document',
      icon: Icons.health_and_safety_outlined,
      status: _DocUploadStatus.expiring,
      expiryDate: 'Expires: Aug 15, 2026',
    ),
    _DocumentItem(
      title: 'Profile Photo',
      subtitle: 'Clear photo of your face',
      icon: Icons.camera_alt_outlined,
      status: _DocUploadStatus.approved,
    ),
    _DocumentItem(
      title: 'Vehicle Photo',
      subtitle: 'Photo of your vehicle (front view)',
      icon: Icons.car_rental_outlined,
      status: _DocUploadStatus.approved,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Documents'),
      ),
      body: Column(
        children: [
          _buildStatusHeader(),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _documents.length,
              itemBuilder: (context, index) {
                return _buildDocumentCard(_documents[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusHeader() {
    final approvedCount =
        _documents.where((d) => d.status == _DocUploadStatus.approved).length;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: approvedCount == _documents.length
            ? const Color(0xFF00B14F).withAlpha(20)
            : Colors.orange.withAlpha(20),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: approvedCount == _documents.length
              ? const Color(0xFF00B14F).withAlpha(50)
              : Colors.orange.withAlpha(50),
        ),
      ),
      child: Row(
        children: [
          Icon(
            approvedCount == _documents.length
                ? Icons.check_circle
                : Icons.info_outline,
            color: approvedCount == _documents.length
                ? const Color(0xFF00B14F)
                : Colors.orange,
            size: 28,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  approvedCount == _documents.length
                      ? 'All Documents Verified'
                      : 'Verification Status',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$approvedCount of ${_documents.length} documents approved',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentCard(_DocumentItem doc) {
    final statusConfig = switch (doc.status) {
      _DocUploadStatus.approved => (
          color: const Color(0xFF00B14F),
          icon: Icons.check_circle,
          label: 'Approved',
        ),
      _DocUploadStatus.pending => (
          color: Colors.orange,
          icon: Icons.pending,
          label: 'Pending Review',
        ),
      _DocUploadStatus.rejected => (
          color: const Color(0xFFFF4444),
          icon: Icons.cancel,
          label: 'Rejected',
        ),
      _DocUploadStatus.expiring => (
          color: Colors.orange,
          icon: Icons.warning_amber,
          label: 'Expiring Soon',
        ),
      _DocUploadStatus.notUploaded => (
          color: Colors.grey,
          icon: Icons.cloud_upload,
          label: 'Not Uploaded',
        ),
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: statusConfig.color.withAlpha(20),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(doc.icon, color: statusConfig.color, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doc.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        doc.subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                      if (doc.expiryDate != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          doc.expiryDate!,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.orange,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusConfig.color.withAlpha(20),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusConfig.icon, size: 14, color: statusConfig.color),
                      const SizedBox(width: 4),
                      Text(
                        statusConfig.label,
                        style: TextStyle(
                          fontSize: 12,
                          color: statusConfig.color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () {
                    _showUploadOptions(context, doc);
                  },
                  icon: Icon(
                    doc.status == _DocUploadStatus.notUploaded
                        ? Icons.cloud_upload
                        : Icons.refresh,
                    size: 16,
                  ),
                  label: Text(
                    doc.status == _DocUploadStatus.notUploaded
                        ? 'Upload'
                        : 'Re-upload',
                    style: const TextStyle(fontSize: 13),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF00B14F),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showUploadOptions(BuildContext context, _DocumentItem doc) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade600,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Upload ${doc.title}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ListTile(
                  leading: const Icon(Icons.camera_alt, color: Color(0xFF00B14F)),
                  title: const Text('Take Photo'),
                  subtitle: const Text('Use your camera to capture the document'),
                  onTap: () {
                    Navigator.pop(context);
                    // TODO: Open camera
                  },
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  tileColor: Colors.grey.shade900,
                ),
                const SizedBox(height: 8),
                ListTile(
                  leading: const Icon(Icons.photo_library, color: Color(0xFF00B14F)),
                  title: const Text('Choose from Gallery'),
                  subtitle: const Text('Select an existing photo'),
                  onTap: () {
                    Navigator.pop(context);
                    // TODO: Open gallery
                  },
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  tileColor: Colors.grey.shade900,
                ),
                const SizedBox(height: 8),
                ListTile(
                  leading: const Icon(Icons.picture_as_pdf, color: Color(0xFF00B14F)),
                  title: const Text('Upload PDF'),
                  subtitle: const Text('Select a PDF document'),
                  onTap: () {
                    Navigator.pop(context);
                    // TODO: Open file picker
                  },
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  tileColor: Colors.grey.shade900,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

enum _DocUploadStatus {
  approved,
  pending,
  rejected,
  expiring,
  notUploaded,
}

class _DocumentItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final _DocUploadStatus status;
  final String? expiryDate;

  const _DocumentItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.status = _DocUploadStatus.notUploaded,
    this.expiryDate,
  });
}
