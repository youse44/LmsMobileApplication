import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class CourseDetailsScreen extends StatefulWidget {
  final String courseTitle;
  final String videoId;

  const CourseDetailsScreen({super.key, required this.courseTitle, required this.videoId});

  @override
  State<CourseDetailsScreen> createState() => _CourseDetailsScreenState();
}

class _CourseDetailsScreenState extends State<CourseDetailsScreen> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      initialVideoId: widget.videoId,
      flags: const YoutubePlayerFlags(autoPlay: true, mute: false),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.courseTitle), backgroundColor: Colors.indigo),
      body: Column(
        children: [
          YoutubePlayer(controller: _controller, showVideoProgressIndicator: true),
          const Padding(
            padding: EdgeInsets.all(15.0),
            child: Text("Lectures List", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: ListView(
              children: [
                _buildLectureTile("1", "Introduction"),
                _buildLectureTile("2", "First Lesson Details"),
                _buildLectureTile("3", "Practical Assignment"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLectureTile(String num, String title) {
    return ListTile(
      leading: CircleAvatar(child: Text(num)),
      title: Text(title),
      trailing: const Icon(Icons.play_circle_fill, color: Colors.indigo),
    );
  }
}
