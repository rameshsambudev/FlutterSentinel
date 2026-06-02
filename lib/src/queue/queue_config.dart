/// Configuration for the local event queue.
class QueueConfig {
  /// Max events to hold in queue before flushing.
  final int batchSize;

  /// Flush interval in seconds.
  final int flushIntervalSeconds;

  /// Max retries for failed exports.
  final int maxRetries;

  /// Whether to persist queue to disk (survives app restart).
  final bool persistToDisk;

  /// Max events to store on disk.
  final int maxStoredEvents;

  const QueueConfig({
    this.batchSize = 20,
    this.flushIntervalSeconds = 30,
    this.maxRetries = 3,
    this.persistToDisk = true,
    this.maxStoredEvents = 500,
  });
}
