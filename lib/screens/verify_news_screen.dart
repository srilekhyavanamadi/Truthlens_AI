import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/ai_service.dart';
import '../services/history_service.dart';
import 'history_screen.dart';

class VerifyNewsScreen extends StatefulWidget {
  const VerifyNewsScreen({super.key});

  @override
  State<VerifyNewsScreen> createState() => _VerifyNewsScreenState();
}

class _VerifyNewsScreenState extends State<VerifyNewsScreen> {
  final TextEditingController newsController = TextEditingController();
  final AIService aiService = AIService();

  String result = "";
  bool loading = false;

  @override
  void dispose() {
    newsController.dispose();
    super.dispose();
  }

  Future<void> analyzeNews() async {
    if (newsController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter news or a URL."),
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
          await aiService.verifyNews(newsController.text.trim());
          print(response);
      setState(() {
        result = response;
        loading = false;
      });

      HistoryService.addHistory(
        type: "News",
        input: newsController.text,
        result: response,
      );
    } catch (e) {
      setState(() {
        loading = false;
        result = "Error: $e";
      });
    }
  }
String getVerdict() {
  final text = result.toUpperCase();

  if (text.contains("VERDICT: REAL")) {
    return "REAL";
  }

  if (text.contains("VERDICT: FAKE")) {
    return "FAKE";
  }

  if (text.contains("AI SERVER BUSY")) {
    return "SERVER BUSY";
  }

  return "UNKNOWN";
}

Color getVerdictColor() {
  final verdict = getVerdict();

  if (verdict == "REAL") {
    return Colors.green;
  }

  if (verdict == "FAKE") {
    return Colors.red;
  }

  return Colors.orange;
}
String getConfidence() {
  final regex = RegExp(r'Confidence:\s*(.*)');
  final match = regex.firstMatch(result);

  if (match != null) {
    return match.group(1) ?? "--";
  }

  return "--";
}
String getReason() {
  final regex = RegExp(
    r'Reason:\s*(.*?)\s*Advice:',
    dotAll: true,
    caseSensitive: false,
  );

  final match = regex.firstMatch(result);

  if (match != null) {
    return match.group(1)?.trim() ?? "";
  }

  return "";
}

String getAdvice() {
  final regex = RegExp(
    r'Advice:\s*(.*)',
    dotAll: true,
    caseSensitive: false,
  );

  final match = regex.firstMatch(result);

  if (match != null) {
    return match.group(1)?.trim() ?? "";
  }

  return "";
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF4F7FC),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.blue,
        centerTitle: true,
        title: const Text(
          "Verify News",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const HistoryScreen(),
                ),
              );
            },
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

            const SizedBox(height: 10),

           Text(
  "Paste News or URL",
  style: TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: Color(0xFF1565C0),
    letterSpacing: 0.5,
  ),
),

            const SizedBox(height: 8),

            Text(
              "AI will analyze whether the news is real or fake.",
              style: TextStyle(
                color: const Color.fromARGB(255, 53, 53, 110),
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: newsController,
              maxLines: 8,
              decoration: InputDecoration(
  hintText: "Paste the news article or website link here...",
  hintStyle: TextStyle(
    color: const Color.fromARGB(255, 30, 2, 23),
  ),
  prefixIcon: const Padding(
    padding: EdgeInsets.only(bottom: 110),
    child: Icon(
      Icons.article_outlined,
      color: Colors.blue,
    ),
  ),
  filled: true,
  fillColor: Colors.white,
  contentPadding: const EdgeInsets.all(20),

  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(18),
    borderSide: BorderSide.none,
  ),

  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(18),
    borderSide: BorderSide(
      color: Colors.grey.shade300,
      width: 1.2,
    ),
  ),

  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(18),
    borderSide: const BorderSide(
      color: Colors.blue,
      width: 2,
    ),
  ),
),
              ),
            

            const SizedBox(height: 25),

            SizedBox(
  width: double.infinity,
  height: 58,
  child: ElevatedButton.icon(
    onPressed: loading ? null : analyzeNews,
    icon: const Icon(Icons.search_rounded),
    label: const Text(
      "Analyze News",
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    ),
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFF1565C0),
      foregroundColor: Colors.white,
      elevation: 8,
      shadowColor: Colors.blue.withOpacity(0.35),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
    ),
  ),
),

            const SizedBox(height: 30),
                        if (loading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(30),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (result.isNotEmpty)
              Card(
                elevation: 8,
                shadowColor: Colors.blue.withOpacity(0.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(
                            Icons.fact_check,
                            color: Colors.blue,
                            size: 28,
                          ),
                          SizedBox(width: 10),
                          Text(
                            "Analysis Result",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const Divider(height: 30),

Center(
  child: Container(
    padding: const EdgeInsets.symmetric(
      horizontal: 24,
      vertical: 12,
    ),
    decoration: BoxDecoration(
      color: getVerdictColor(),
      borderRadius: BorderRadius.circular(35),
      boxShadow: [
        BoxShadow(
          color: getVerdictColor().withOpacity(0.35),
          blurRadius: 12,
          offset: const Offset(0, 5),
        ),
      ],
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          getVerdict() == "REAL"
              ? Icons.verified
              : getVerdict() == "FAKE"
                  ? Icons.gpp_bad
                  : Icons.help_outline,
          color: Colors.white,
          size: 24,
        ),
        const SizedBox(width: 10),
        Text(
          getVerdict(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
      ],
    ),
  ),
),

const SizedBox(height: 20),

Card(
  color: Colors.orange.shade50,
  elevation: 0,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(15),
  ),
  child: Padding(
    padding: const EdgeInsets.all(15),
    child: Row(
      children: [
        const Icon(
          Icons.speed,
          color: Colors.orange,
        ),
        const SizedBox(width: 10),
        const Text(
          "Confidence",
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Spacer(),
        Text(
          getConfidence(),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.orange,
          ),
        ),
      ],
    ),
  ),
),

Card(
  color: Colors.blue.shade50,
  elevation: 0,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(15),
  ),
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.info, color: Colors.blue),
            SizedBox(width: 8),
            Text(
              "Reason",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        
          Text(
  getReason(),
  style: const TextStyle(
    fontSize: 16,
    color: Colors.black87,
    fontWeight: FontWeight.w500,
    height: 1.6,
  ),
),
        
      ],
    ),
  ),
),

const SizedBox(height: 15),

Card(
  color: Colors.green.shade50,
  elevation: 0,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(15),
  ),
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.tips_and_updates,
                color: Colors.green),
            SizedBox(width: 8),
            Text(
              "Advice",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
      Text(
  getAdvice(),
  style: const TextStyle(
    fontSize: 16,
    color: Colors.black87,
    fontWeight: FontWeight.w500,
    height: 1.6,
  ),
),
      ],
    ),
  ),
),


                      const SizedBox(height: 25),

                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Clipboard.setData(
                                  ClipboardData(text: result),
                                );

                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Result copied successfully",
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.copy),
                              label: const Text("Copy"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                setState(() {
                                  newsController.clear();
                                  result = "";
                                });
                              },
                              icon: const Icon(Icons.refresh),
                              label: const Text("Clear"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.grey.shade200,
                                foregroundColor: Colors.black87,
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              )
            else
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(30),
                  child: Column(
                    children: [
                      Icon(
                        Icons.fact_check_outlined,
                        size: 60,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 15),
                      Text(
                        "Analysis result will appear here.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}