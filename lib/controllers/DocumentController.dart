// controllers/DocumentController.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';

class DocumentController with ChangeNotifier {
  final Dio _dio = Dio();
  bool _isDownloading = false;
  double _downloadProgress = 0.0;
  String? _currentDownloadId;

  bool get isDownloading => _isDownloading;
  double get downloadProgress => _downloadProgress;
  String? get currentDownloadId => _currentDownloadId;

  // Method to view document
  Future<void> viewDocument(BuildContext context, dynamic document) async {
    if (document?.path == null) {
      _showSnackBar(context, 'Document path not available');
      return;
    }

    String documentUrl = 'https://staging.egovmz.in/${document.path}';
    
    // Check if file is already downloaded
    String? localPath = await _getLocalFilePath(document.name ?? 'document', document.path!);
    File localFile = File(localPath);
    
    if (await localFile.exists()) {
      // Open local file
      await _openFile(localPath);
    } else {
      // Show document in dialog or webview
      _showDocumentDialog(context, document, documentUrl);
    }
  }

  // Method to download document
  Future<void> downloadDocument(BuildContext context, dynamic document) async {
    if (document?.path == null) {
      _showSnackBar(context, 'Document path not available');
      return;
    }

    // Check storage permission
    if (!await _checkStoragePermission()) {
      _showSnackBar(context, 'Storage permission denied');
      return;
    }

    String documentUrl = 'https://staging.egovmz.in/${document.path}';
    String fileName = document.name ?? 'document_${DateTime.now().millisecondsSinceEpoch}';
    String fileExtension = _getFileExtension(document.path!);
    
    try {
      _isDownloading = true;
      _currentDownloadId = document.path;
      notifyListeners();

      // Get download directory
      final directory = await getExternalStorageDirectory();
      final savePath = '${directory?.path}/$fileName$fileExtension';

      // Download file
      await _dio.download(
        documentUrl,
        savePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            _downloadProgress = (received / total * 100);
            notifyListeners();
          }
        },
      );

      _isDownloading = false;
      _downloadProgress = 0.0;
      _currentDownloadId = null;
      notifyListeners();

      _showSnackBar(context, 'Document downloaded successfully');
      
      // Ask to open file
      _showOpenFileDialog(context, savePath, fileName);

    } catch (e) {
      _isDownloading = false;
      _downloadProgress = 0.0;
      _currentDownloadId = null;
      notifyListeners();
      
      _showSnackBar(context, 'Download failed: ${e.toString()}');
    }
  }

  // Check storage permission
  Future<bool> _checkStoragePermission() async {
    var status = await Permission.storage.status;
    if (status.isGranted) {
      return true;
    } else {
      status = await Permission.storage.request();
      return status.isGranted;
    }
  }

  // Get local file path for cached files
  Future<String> _getLocalFilePath(String fileName, String documentPath) async {
    final directory = await getTemporaryDirectory();
    String fileExtension = _getFileExtension(documentPath);
    return '${directory.path}/$fileName$fileExtension';
  }

  // Get file extension from path
  String _getFileExtension(String path) {
    try {
      return '.${path.split('.').last}';
    } catch (e) {
      return '.pdf'; // default extension
    }
  }

  // Open downloaded file using open_filex
  Future<void> _openFile(String filePath) async {
    try {
      final result = await OpenFilex.open(filePath);
      print('Open file result: ${result.message}');
    } catch (e) {
      print('Error opening file: $e');
    }
  }

  // Show document in dialog
  void _showDocumentDialog(BuildContext context, dynamic document, String documentUrl) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(document.type?.name ?? 'Document'),
        content: Container(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (document.mime != null && document.mime!.startsWith('image/'))
                Image.network(
                  documentUrl,
                  height: 200,
                  fit: BoxFit.contain,
                )
              else
                Column(
                  children: [
                    Icon(Icons.insert_drive_file, size: 60, color: Colors.grey),
                    SizedBox(height: 16),
                    Text(
                      '${document.type?.name ?? document.name ?? 'Document'}',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Preview not available for this file type.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              downloadDocument(context, document);
            },
            child: Text('Download'),
          ),
        ],
      ),
    );
  }

  // Show open file dialog after download
  void _showOpenFileDialog(BuildContext context, String filePath, String fileName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Download Complete'),
        content: Text('$fileName has been downloaded successfully.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _openFile(filePath);
            },
            child: Text('Open File'),
          ),
        ],
      ),
    );
  }

  // Show snackbar
  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: Duration(seconds: 3),
      ),
    );
  }

  // Cancel download
  void cancelDownload() {
    _isDownloading = false;
    _downloadProgress = 0.0;
    _currentDownloadId = null;
    notifyListeners();
  }

  // Dispose method
  @override
  void dispose() {
    _dio.close();
    super.dispose();
  }
}