import '../services/scanner_repository.dart';

class ScanPayload {
  const ScanPayload({required this.result, required this.eventName});
  final ScanResult result;
  final String eventName;
}
