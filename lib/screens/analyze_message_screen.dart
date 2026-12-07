import 'package:flutter/material.dart';
import '../services/ai_service.dart';
import '../widgets/result_card.dart';
import '../services/history_service.dart';

class AnalyzeMessageScreen extends StatefulWidget {
  const AnalyzeMessageScreen({super.key});

  @override
  State<AnalyzeMessageScreen> createState() =>
      _AnalyzeMessageScreenState();
}

class _AnalyzeMessageScreenState
    extends State<AnalyzeMessageScreen> {
  final TextEditingController messageController =
      TextEditingController();

  final AIService aiService = AIService();

  String result = "";
  bool loading = false;

  Future<void> analyzeMessage() async {
    if (messageController.text.trim().isEmpty) return;

    setState(() {
      loading = true;
      result = "";
    });

    String response =
        await aiService.analyzeMessage(messageController.text);

    setState(() {
      result = response;
      loading = false;
    });
    HistoryService.addHistory(
  type: "Message",
  input: messageController.text,
  result: response,
);
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Analyze Message"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: messageController,
              maxLines: 8,
              decoration: const InputDecoration(
                hintText: "Paste SMS, WhatsApp or Email...",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: analyzeMessage,
                child: const Text("Analyze"),
              ),
            ),
            const SizedBox(height: 25),
            loading
                ? const CircularProgressIndicator()
                : ResultCard(
                    result: result.isEmpty
                        ? "Result will appear here."
                        : result,
                  ),
          ],
        ),
      ),
    );
  }
}