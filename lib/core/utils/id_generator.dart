import 'package:uuid/uuid.dart';

class IdGenerator {
  static const _uuid = Uuid();

  static String nextUuid() => _uuid.v4();

  static String nextOrderNumber(int sequence) {
    final year = DateTime.now().year;
    return "SO-$year-${sequence.toString().padLeft(4, '0')}";
  }

  static String nextMoNumber(int sequence) {
    final year = DateTime.now().year;
    return "MO-$year-${sequence.toString().padLeft(4, '0')}";
  }

  static String nextWoNumber(String moNumber, int step) {
    return "$moNumber-WO-$step";
  }
}
