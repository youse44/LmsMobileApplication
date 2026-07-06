import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class InstructorDashboard extends StatefulWidget {
  const InstructorDashboard({super.key});

  @override
  State<InstructorDashboard> createState() =>
      _InstructorDashboardState();
}

class _InstructorDashboardState
    extends State<InstructorDashboard> {

  int materialCount = 14;
  int announcementCount = 5;

  // =========================
  // Upload PDF / Files
  // =========================
  Future<void> _pickAndUploadFile() async {
    try {

      PermissionStatus status =
          await Permission.storage.request();

      if (!status.isGranted) {
        Get.snackbar(
          "Permission Denied",
          "Storage permission is required",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      FilePickerResult? result =
          await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'pdf',
          'doc',
          'docx',
          'jpg',
          'jpeg',
          'png',
        ],
      );

      if (result != null) {

        PlatformFile file = result.files.single;

        String fileName = file.name;

        Get.snackbar(
          "Uploading",
          fileName,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );

        final dir =
            await getApplicationDocumentsDirectory();

        final savedFile =
            File('${dir.path}/$fileName');

        if (file.path != null) {
          await File(file.path!)
              .copy(savedFile.path);
        } else if (file.bytes != null) {
          await savedFile
              .writeAsBytes(file.bytes!);
        }

        final box = GetStorage();

        List<String> uploadedFiles =
            box.read('uploadedFiles') ?? [];

        uploadedFiles.add(savedFile.path);

        box.write(
          'uploadedFiles',
          uploadedFiles,
        );

        setState(() {
          materialCount++;
        });

        Get.snackbar(
          "Success",
          "File uploaded successfully",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }

    } catch (e) {

      Get.snackbar(
        "Error",
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // =========================
  // Add Course Image
  // =========================
  Future<void> _addCourseWithImage() async {
    try {

      PermissionStatus status =
          await Permission.storage.request();

      if (!status.isGranted) {
        Get.snackbar(
          "Permission Denied",
          "Storage permission is required",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      final picker = ImagePicker();

      final pickedFile =
          await picker.pickImage(
        source: ImageSource.gallery,
      );

      if (pickedFile != null) {

        final dir =
            await getApplicationDocumentsDirectory();

        final fileName =
            'course_${DateTime.now().millisecondsSinceEpoch}.jpg';

        final savedFile =
            File('${dir.path}/$fileName');

        await File(pickedFile.path)
            .copy(savedFile.path);

        final box = GetStorage();

        List<String> uploadedFiles =
            box.read('uploadedFiles') ?? [];

        uploadedFiles.add(savedFile.path);

        box.write(
          'uploadedFiles',
          uploadedFiles,
        );

        setState(() {
          materialCount++;
        });

        Get.snackbar(
          "Success",
          "Course image added successfully",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }

    } catch (e) {

      Get.snackbar(
        "Error",
        "Failed to add image: $e",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // =========================
  // Build UI
  // =========================
  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: Colors.grey.shade100,

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.orangeAccent,
        title: const Text(
          "Instructor Dashboard",
        ),
      ),

      body: SingleChildScrollView(

        padding: const EdgeInsets.all(20),

        child: Column(

          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [

            // =========================
            // Welcome
            // =========================
            const Text(
              "Welcome back,",
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),

            const Text(
              "Dr. Haymen Hassan",
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),

            const SizedBox(height: 30),

            // =========================
            // Management Hub
            // =========================
            const Text(
              "Management Hub",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            // Upload PDF
            _buildActionCard(
              "Upload Lecture (PDF)",
              "Add new materials to Logic Design",
              Icons.picture_as_pdf,
              Colors.redAccent,
              () => _showUploadDialog(
                context,
                "Upload PDF File",
              ),
            ),

            // Add Image
            _buildActionCard(
              "Add Course Image",
              "Add an image for your course",
              Icons.image,
              Colors.blue,
              _addCourseWithImage,
            ),

            // Announcement
            _buildActionCard(
              "Post Announcement",
              "Send notifications to students",
              Icons.campaign_rounded,
              Colors.orange,
              () {
                setState(() {
                  announcementCount++;
                });

                Get.snackbar(
                  "Announcement",
                  "Announcement posted successfully",
                  backgroundColor: Colors.orange,
                  colorText: Colors.white,
                );
              },
            ),

            // Student submissions
            _buildActionCard(
              "View Student Submissions",
              "Check assignments & projects",
              Icons.assignment_ind_rounded,
              Colors.blueAccent,
              () {

                Get.snackbar(
                  "Submissions",
                  "Fetching student list...",
                  snackPosition:
                      SnackPosition.BOTTOM,
                  backgroundColor: Colors.white,
                );
              },
            ),

            const SizedBox(height: 30),

            // =========================
            // Stats
            // =========================
            Row(
              children: [

                _buildStatBox(
                  "120",
                  "Students",
                  Icons.groups,
                ),

                const SizedBox(width: 15),

                _buildStatBox(
                  "$materialCount",
                  "Materials",
                  Icons.cloud_done,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // =========================
  // Action Card Widget
  // =========================
  Widget _buildActionCard(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback tap,
  ) {

    return Card(

      margin: const EdgeInsets.only(
        bottom: 15,
      ),

      shape: RoundedRectangleBorder(
        borderRadius:
            BorderRadius.circular(20),
      ),

      elevation: 2,

      child: ListTile(

        onTap: tap,

        contentPadding:
            const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 10,
        ),

        leading: CircleAvatar(
          backgroundColor:
              color.withOpacity(0.1),
          child: Icon(
            icon,
            color: color,
          ),
        ),

        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Text(
          subtitle,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),

        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: Colors.grey,
        ),
      ),
    );
  }

  // =========================
  // Stat Box Widget
  // =========================
  Widget _buildStatBox(
    String val,
    String label,
    IconData icon,
  ) {

    return Expanded(

      child: Container(

        padding: const EdgeInsets.all(20),

        decoration: BoxDecoration(

          color: Colors.white,

          borderRadius:
              BorderRadius.circular(20),

          border: Border.all(
            color: Colors.black12,
          ),
        ),

        child: Column(

          children: [

            Icon(
              icon,
              color: Colors.orangeAccent,
              size: 30,
            ),

            const SizedBox(height: 10),

            Text(
              val,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================
  // Upload Dialog
  // =========================
  void _showUploadDialog(
    BuildContext context,
    String title,
  ) {

    Get.defaultDialog(

      title: title,

      titleStyle: const TextStyle(
        fontWeight: FontWeight.bold,
      ),

      content: Column(

        children: [

          const TextField(

            decoration: InputDecoration(

              hintText: "Enter Title",

              border: OutlineInputBorder(),

              prefixIcon: Icon(Icons.edit),
            ),
          ),

          const SizedBox(height: 20),

          InkWell(

            onTap: _pickAndUploadFile,

            child: Container(

              padding: const EdgeInsets.all(20),

              width: double.infinity,

              decoration: BoxDecoration(

                color: Colors.orangeAccent
                    .withOpacity(0.1),

                borderRadius:
                    BorderRadius.circular(15),

                border: Border.all(
                  color: Colors.orangeAccent,
                ),
              ),

              child: const Column(

                children: [

                  Icon(
                    Icons.cloud_upload_rounded,
                    size: 50,
                    color: Colors.orangeAccent,
                  ),

                  SizedBox(height: 10),

                  Text(
                    "Select File From Storage",
                    style: TextStyle(
                      fontWeight:
                          FontWeight.bold,
                      color:
                          Colors.orangeAccent,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      textCancel: "Cancel",

      cancelTextColor: Colors.red,
    );
  }
}