import 'package:llamadart/llamadart.dart';

/// Local GGUF inference wrapper. Supply the device-local GGUF file path.
/// Model loading is intentionally explicit so the 469 MB model is not bundled
/// inside the app or downloaded unexpectedly. Web support for GGUF is experimental.
class LocalQwenService {
  LlamaEngine? _engine;
  bool get isLoaded => _engine != null;

  Future<void> loadModel(String ggufPath) async {
    if (_engine != null) await unload();
    _engine = await LlamaEngine.load(
      LlamaModel(ModelSource.path(ggufPath)),
    );
  }

  /// Converts the user's natural-language request into search terms and
  /// descriptive concepts. Dataset retrieval remains deterministic/local.
  Future<String> expandMovieQuery(String query) async {
    final engine = _engine;
    if (engine == null) throw StateError('Load the Qwen GGUF model first.');
    final prompt = '''You are a movie-search query understanding assistant.
Rewrite the user's request into concise searchable concepts for a movie catalog.
Include relevant themes, plot concepts, mood, genres, and entities.
Do not recommend or invent movie titles. Output only a short comma-separated list.
User request: $query''';
    final response = await engine.create(
      [LlamaChatMessage.fromText(role: LlamaChatRole.user, text: prompt)],
      params: const GenerationParams(maxTokens: 96),
    ).text();
    return response.trim();
  }

  Future<void> unload() async {
    final engine = _engine;
    _engine = null;
    if (engine != null) await engine.dispose();
  }
}
