import '../models/history_items.dart';

class HistoryService {
  static final List<HistoryItem> history = [];

  static void addHistory({
  required String type,
  required String input,
  required String result,
}) {
  history.insert(
    0,
    HistoryItem(
      type: type,
      input: input,
      result: result,
      time: DateTime.now(),
    ),
  );

  print("History Count: ${history.length}");
}
}