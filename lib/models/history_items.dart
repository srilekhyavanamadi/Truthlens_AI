class HistoryItem {
  final String type;
  final String input;
  final String result;
  final DateTime time;

  HistoryItem({
    required this.type,
    required this.input,
    required this.result,
    required this.time,
  });
}