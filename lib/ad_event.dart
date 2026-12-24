/// Ad lifecycle events emitted by the i-mobile Flutter plugin.
///
/// Each [AdEvent] identifies an event and the advertising spot that emitted it.
library;

/// An event reported by the native i-mobile advertising SDK.
///
/// Typical [name] values include `onAdReady`, `onAdShow`, `onAdClosed`,
/// `onAdClick`, and `onFailed`. Not every event is emitted for every ad format.
class AdEvent {
  /// The native event name, such as `onAdReady` or `onFailed`.
  final String name;

  /// The advertising spot ID associated with this event.
  final String spotId;

  /// Creates an ad event with the given [name] and [spotId].
  AdEvent({required this.name, required this.spotId});

  /// Creates an event from a map received over the platform event channel.
  ///
  /// Reads the `event` and `spotId` entries. Missing values become empty
  /// strings; the spot identifier is converted to a string when necessary.
  factory AdEvent.fromMap(Map<dynamic, dynamic> map) {
    return AdEvent(
      name: map['event'] as String? ?? '',
      spotId: map['spotId']?.toString() ?? '',
    );
  }

  @override
  String toString() => 'AdEvent(name: $name, spotId: $spotId)';
}
