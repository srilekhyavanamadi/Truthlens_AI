class ApiKey {
  // Provide this value at build/run time with --dart-define=GEMINI_API_KEY=YOUR_KEY.
  // Do not commit API keys to source control.
  static const String geminiApiKey = String.fromEnvironment('GEMINI_API_KEY');
}
