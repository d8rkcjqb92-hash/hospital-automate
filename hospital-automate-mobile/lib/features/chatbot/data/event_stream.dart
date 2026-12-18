import 'dart:convert';

/// One Server-Sent Event of the chatbot's reply.
typedef ServerEvent = ({String kind, Map<String, Object?> data});

/// Reads Server-Sent Events from raw [bytes]. Pieces can end anywhere, even
/// inside a Hindi letter; comment frames (the server's heartbeat) are skipped.
Stream<ServerEvent> readServerEvents(Stream<List<int>> bytes) async* {
  var kind = 'message';
  final data = <String>[];
  final lines = const LineSplitter().bind(utf8.decoder.bind(bytes));
  await for (final line in lines) {
    if (line.isEmpty) {
      if (data.isNotEmpty) {
        final json = jsonDecode(data.join('\n'));
        if (json is Map<String, Object?>) yield (kind: kind, data: json);
      }
      kind = 'message';
      data.clear();
    } else if (line.startsWith('event:')) {
      kind = line.substring(6).trim();
    } else if (line.startsWith('data:')) {
      data.add(line.substring(5).trimLeft());
    }
  }
}
