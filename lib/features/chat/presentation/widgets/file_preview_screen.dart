import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:photo_view/photo_view.dart';
import 'package:video_player/video_player.dart';

class FilePreviewScreen extends StatefulWidget {
  final File? file;
  final String? networkUrl;
  final String fileName;
  final String fileType;

  const FilePreviewScreen({
    Key? key,
    this.file,
    this.networkUrl,
    required this.fileName,
    required this.fileType,
  }) : super(key: key);

  @override
  State<FilePreviewScreen> createState() => _FilePreviewScreenState();
}

class _FilePreviewScreenState extends State<FilePreviewScreen> {
  VideoPlayerController? _videoController;

  @override
  void initState() {
    super.initState();
    if (widget.fileType.startsWith('video/') && widget.file != null) {
      _videoController = VideoPlayerController.file(widget.file!)
        ..initialize().then((_) => setState(() {}));
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          widget.fileName,
          style: const TextStyle(color: Colors.white),
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: Center(
        child: _buildPreviewContent(),
      ),
    );
  }

  Widget _buildPreviewContent() {
    if (widget.fileType.startsWith('image/')) {
      return _buildImagePreview();
    } else if (widget.fileType.startsWith('video/')) {
      return _buildVideoPreview();
    } else {
      return _buildFilePreview();
    }
  }

  Widget _buildImagePreview() {
    if (widget.file != null) {
      return PhotoView(
        imageProvider: FileImage(widget.file!),
        minScale: PhotoViewComputedScale.contained,
        maxScale: PhotoViewComputedScale.covered * 2,
      );
    } else if (widget.networkUrl != null) {
      return PhotoView(
        imageProvider: NetworkImage(widget.networkUrl!),
        minScale: PhotoViewComputedScale.contained,
        maxScale: PhotoViewComputedScale.covered * 2,
      );
    }
    return const Text('Image not available', style: TextStyle(color: Colors.white));
  }

  Widget _buildVideoPreview() {
    if (_videoController?.value.isInitialized == true) {
      return GestureDetector(
        onTap: () {
          setState(() {
            _videoController!.value.isPlaying
                ? _videoController!.pause()
                : _videoController!.play();
          });
        },
        child: Stack(
          alignment: Alignment.center,
          children: [
            AspectRatio(
              aspectRatio: _videoController!.value.aspectRatio,
              child: VideoPlayer(_videoController!),
            ),
            if (!_videoController!.value.isPlaying)
              const Icon(Icons.play_circle_fill, size: 64, color: Colors.white70),
          ],
        ),
      );
    }
    return const CircularProgressIndicator();
  }

  Widget _buildFilePreview() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          _getFileIcon(widget.fileType),
          size: 80,
          color: Colors.white,
        ),
        const SizedBox(height: 16),
        Text(
          widget.fileName,
          style: const TextStyle(color: Colors.white, fontSize: 18),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          widget.fileType,
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ],
    );
  }

  IconData _getFileIcon(String fileType) {
    if (fileType.contains('pdf')) return Icons.picture_as_pdf;
    if (fileType.contains('doc')) return Icons.description;
    if (fileType.contains('audio')) return Icons.audiotrack;
    if (fileType.contains('zip') || fileType.contains('rar')) return Icons.archive;
    return Icons.insert_drive_file;
  }
}