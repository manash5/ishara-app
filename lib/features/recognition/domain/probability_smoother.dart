import 'dart:collection';
import 'dart:typed_data';

/// Averages the classifier's last [window] probability vectors (ML brief §2:
/// "average the last ~8 probability vectors"). Losing the hand resets it.
class ProbabilitySmoother {
  ProbabilitySmoother(this.window) : assert(window > 0, 'window must be > 0');

  final int window;
  final _recent = ListQueue<Float32List>();

  /// Adds one frame's probabilities and returns the mean of the recent ones.
  Float64List add(Float32List probabilities) {
    if (_recent.isNotEmpty && _recent.first.length != probabilities.length) {
      throw ArgumentError('probability vectors must have the same length');
    }
    _recent.addLast(probabilities);
    while (_recent.length > window) {
      _recent.removeFirst();
    }
    final mean = Float64List(probabilities.length);
    for (final p in _recent) {
      for (var i = 0; i < p.length; i++) {
        mean[i] += p[i];
      }
    }
    for (var i = 0; i < mean.length; i++) {
      mean[i] /= _recent.length;
    }
    return mean;
  }

  /// How many vectors are in the window right now.
  int get length => _recent.length;

  void reset() => _recent.clear();
}
