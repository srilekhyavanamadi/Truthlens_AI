import 'package:flutter/material.dart';

class ResultCard extends StatelessWidget {
  final String result;

  const ResultCard({
    super.key,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    Color color = Colors.blue;
    IconData icon = Icons.info;

    if (result.toLowerCase().contains("fake")) {
      color = Colors.red;
      icon = Icons.cancel;
    } else if (result.toLowerCase().contains("real")) {
      color = Colors.green;
      icon = Icons.verified;
    }

    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              icon,
              color: color,
              size: 60,
            ),

            const SizedBox(height: 15),

            Text(
              result,
              style: const TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}