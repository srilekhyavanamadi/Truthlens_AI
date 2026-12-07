import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/ai_service.dart';
import '../services/history_service.dart';

class AnalyzeImageScreen extends StatefulWidget {
  const AnalyzeImageScreen({super.key});

  @override
  State<AnalyzeImageScreen> createState() => _AnalyzeImageScreenState();
}

class _AnalyzeImageScreenState extends State<AnalyzeImageScreen> {
  File? selectedImage;

  final ImagePicker picker = ImagePicker();
  final AIService aiService = AIService();

  String result = "";
  bool loading = false;

  Future<void> pickImage() async {
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (image == null) return;

    setState(() {
      selectedImage = File(image.path);
      result = "";
    });
  }

  Future<void> analyzeImage() async {
    if (selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please choose an image first."),
        ),
      );
      return;
    }

    setState(() {
      loading = true;
      result = "";
    });

    try {
      final response =
          await aiService.analyzeImage(selectedImage!);

      setState(() {
        loading = false;
        result = response;
      });
      HistoryService.addHistory(
  type: "Image",
  input: "Image Analysis",
  result: response,
);
    } catch (e) {
      setState(() {
        loading = false;
        result = "Error: $e";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Analyze Image"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton.icon(
              onPressed: pickImage,
              icon: const Icon(Icons.image),
              label: const Text("Choose Image"),
            ),

            const SizedBox(height: 20),

            if (selectedImage != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.file(
                  selectedImage!,
                  height: 250,
                  fit: BoxFit.cover,
                ),
              )
            else
              Container(
                height: 250,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  color: Colors.grey.shade300,
                ),
                child: const Center(
                  child: Text(
                    "No Image Selected",
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),

            const SizedBox(height: 20),

            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: loading ? null : analyzeImage,
                icon: const Icon(Icons.search),
                label: const Text("Analyze Image"),
              ),
            ),

            const SizedBox(height: 20),

            if (loading)
              const Center(
                child: CircularProgressIndicator(),
              ),

            if (result.isNotEmpty)
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    result,
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}