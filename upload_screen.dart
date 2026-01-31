
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:archive/archive_io.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  bool uploading = false;
  double progress = 0;

  Future<void> pickAndUploadVideo() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.video);
    if (result == null) return;

    File file = File(result.files.single.path!);
    String fileName = DateTime.now().millisecondsSinceEpoch.toString();

    setState(() => uploading = true);

    final ref = FirebaseStorage.instance.ref('videos/$fileName.mp4');
    final uploadTask = ref.putFile(file);

    uploadTask.snapshotEvents.listen((event) {
      setState(() {
        progress = event.bytesTransferred / event.totalBytes;
      });
    });

    await uploadTask;

    setState(() {
      uploading = false;
      progress = 0;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Video uploaded successfully')),
    );
  }

  Future<void> createZip() async {
    String? folderPath = await FilePicker.platform.getDirectoryPath();
    if (folderPath == null) return;

    final encoder = ZipFileEncoder();
    final zipPath = '$folderPath/video_subtitle_app.zip';
    encoder.create(zipPath);
    encoder.addDirectory(Directory(folderPath));
    encoder.close();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('ZIP created at $zipPath')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Upload Video / Create ZIP')),
      body: Center(
        child: uploading
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(value: progress),
                  const SizedBox(height: 12),
                  Text('${(progress * 100).toInt()}%')
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: pickAndUploadVideo,
                    icon: const Icon(Icons.upload),
                    label: const Text('Upload Video'),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: createZip,
                    icon: const Icon(Icons.archive),
                    label: const Text('Create ZIP for GitHub'),
                  ),
                ],
              ),
      ),
    );
  }
}
