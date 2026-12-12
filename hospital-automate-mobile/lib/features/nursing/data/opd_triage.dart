import '../../patient/data/record_models.dart';

/// MF-012, as the web's `opdTriagePatients`: today's OPD tokens not yet with
/// the doctor (Waiting, Called, Acknowledged, Ready), lowest token first, one
/// row per patient, leaving out patients the ward list already shows. The
/// server decides whose queue a nurse sees; this only builds the list.
List<QueueToken> opdTriageTokens(
  List<QueueToken> tokens,
  DateTime day, {
  Set<int> listedPatients = const {},
}) {
  final sorted = [
    for (final token in tokens)
      if (token.patientId != null &&
          token.isActive &&
          _sameDay(token.tokenDate, day))
        token,
  ]..sort((a, b) => (a.tokenNumber ?? 0).compareTo(b.tokenNumber ?? 0));
  final seen = {...listedPatients};
  return [
    for (final token in sorted)
      if (seen.add(token.patientId!)) token,
  ];
}

bool _sameDay(DateTime? a, DateTime b) =>
    a != null && a.year == b.year && a.month == b.month && a.day == b.day;
