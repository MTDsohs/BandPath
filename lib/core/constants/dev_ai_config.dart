class DevAiConfig {
  static const bool useDirectLlamaApi = true;

  // DEV ONLY:
  // Provide this key only for local testing with:
  // --dart-define=GROQ_API_KEY=your_key
  // Do not commit a real API key.
  // Do not use this in production.
  static const String groqApiKey = String.fromEnvironment('GROQ_API_KEY');
  // static const String groqApiKey = String.fromEnvironment('GROQ_API_KEY');

  static const String llamaModel = 'llama-3.3-70b-versatile';
}
