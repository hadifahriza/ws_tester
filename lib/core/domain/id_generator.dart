/// Produces unique ids for new entities.
abstract interface class IdGenerator {
  String next();
}

/// Time-based ids; unique for anything not created in the same microsecond.
class TimestampIdGenerator implements IdGenerator {
  const TimestampIdGenerator();

  @override
  String next() => DateTime.now().microsecondsSinceEpoch.toRadixString(36);
}
