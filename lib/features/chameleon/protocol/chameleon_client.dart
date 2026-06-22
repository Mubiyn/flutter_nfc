import 'dart:async';

import 'chameleon_frame.dart';

typedef ChameleonWriteFn = Future<void> Function(List<int> frame);

/// Sends framed commands and correlates responses by command ID.
class ChameleonClient {
  ChameleonClient({Duration? commandTimeout})
      : _commandTimeout = commandTimeout ?? const Duration(seconds: 8);

  final Duration _commandTimeout;
  final _decoder = ChameleonFrameDecoder();
  final _pending = <int, Completer<ChameleonFrame>>{};
  ChameleonWriteFn? _write;

  void bindTransport({
    required ChameleonWriteFn write,
    required Stream<List<int>> notifications,
  }) {
    _write = write;
    notifications.listen(_onBytes);
  }

  void dispose() {
    for (final c in _pending.values) {
      if (!c.isCompleted) {
        c.completeError(StateError('Chameleon client disposed'));
      }
    }
    _pending.clear();
    _decoder.clear();
  }

  void _onBytes(List<int> bytes) {
    _decoder.addBytes(bytes);
    while (true) {
      final frame = _decoder.tryTakeFrame();
      if (frame == null) break;
      final completer = _pending.remove(frame.command);
      completer?.complete(frame);
    }
  }

  Future<ChameleonFrame> send(int command, [List<int> payload = const []]) async {
    final write = _write;
    if (write == null) {
      throw StateError('Chameleon transport not connected');
    }
    if (_pending.containsKey(command)) {
      throw StateError('Command $command already in flight');
    }

    final completer = Completer<ChameleonFrame>();
    _pending[command] = completer;
    try {
      await write(encodeChameleonFrame(command, payload));
      return await completer.future.timeout(_commandTimeout);
    } on TimeoutException {
      _pending.remove(command);
      rethrow;
    } catch (e) {
      _pending.remove(command);
      rethrow;
    }
  }
}
