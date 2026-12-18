import 'package:shared_preferences/shared_preferences.dart';

/// Remembers which conversation was open, so it is there again after the app
/// restarts. Only its id is kept: the messages are health information and
/// are read back from the server, which checks whose they are.
abstract interface class ChatMemory {
  /// The conversation last open for [owner] (a person at a hospital).
  Future<String?> read(String owner);

  Future<void> write(String owner, String conversationId);

  /// Forgets it: a new chat, or a sign-out.
  Future<void> clear();
}

class SharedPreferencesChatMemory implements ChatMemory {
  const SharedPreferencesChatMemory();

  static const _key = 'hms_chat';

  @override
  Future<String?> read(String owner) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_key);
    return saved != null && saved.length == 2 && saved.first == owner
        ? saved.last
        : null;
  }

  @override
  Future<void> write(String owner, String conversationId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, [owner, conversationId]);
  }

  @override
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}

/// Keeps the id in memory only; for tests.
class InMemoryChatMemory implements ChatMemory {
  final Map<String, String> saved = {};

  @override
  Future<String?> read(String owner) async => saved[owner];

  @override
  Future<void> write(String owner, String conversationId) async =>
      saved[owner] = conversationId;

  @override
  Future<void> clear() async => saved.clear();
}
