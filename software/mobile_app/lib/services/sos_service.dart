class SosService {
  String _clean(String value) {
    return value.replaceAll('\n', ' ').trim();
  }

  String buildSosPacket({
    required String message,
  }) {
    return '${_clean(message)}\n';
  }

  String buildMessagePacket({
    required String message,
  }) {
    return '${_clean(message)}\n';
  }
}