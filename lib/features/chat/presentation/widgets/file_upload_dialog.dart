import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

class FileUploadDialog extends StatelessWidget {
  final Function(File file, String fileName, String fileType) onFileSelected;

  const FileUploadDialog({
    super.key,
    required this.onFileSelected,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Upload File'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.image, color: Colors.blue),
            title: const Text('Image'),
            subtitle: const Text('Upload from gallery'),
            onTap: () => _pickImage(context, ImageSource.gallery),
          ),
          ListTile(
            leading: const Icon(Icons.camera_alt, color: Colors.green),
            title: const Text('Camera'),
            subtitle: const Text('Take a photo'),
            onTap: () => _pickImage(context, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.attach_file, color: Colors.orange),
            title: const Text('Document'),
            subtitle: const Text('Upload a file'),
            onTap: () => _pickFile(context),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ],
    );
  }

  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    try {
      final picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null && context.mounted) {
        final file = File(image.path);
        final fileName = image.name;
        onFileSelected(file, fileName, 'image');
        Navigator.pop(context);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking image: $e')),
        );
      }
    }
  }

  Future<void> _pickFile(BuildContext context) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'txt', 'xlsx', 'pptx'],
      );

      if (result != null && result.files.isNotEmpty && context.mounted) {
        final file = File(result.files.first.path!);
        final fileName = result.files.first.name;
        final extension = fileName.split('.').last.toLowerCase();
        
        String fileType = 'document';
        if (['pdf'].contains(extension)) {
          fileType = 'document';
        } else if (['doc', 'docx'].contains(extension)) {
          fileType = 'document';
        } else if (['xlsx', 'xls'].contains(extension)) {
          fileType = 'document';
        }

        onFileSelected(file, fileName, fileType);
        Navigator.pop(context);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking file: $e')),
        );
      }
    }
  }
}
