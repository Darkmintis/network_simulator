/// Real network condition simulation for Flutter debug builds.
///
/// Shapes app traffic through a local **Android** VPN tunnel using latency,
/// jitter, bandwidth caps, packet loss, and offline presets.
///
/// ```dart
/// await NetworkSimulator.init();
/// // MaterialApp(builder: (c, child) => NetworkSimulator.wrap(child: child!));
/// await NetworkSimulator.startTunnel();
/// NetworkSimulator.setMode(NetworkMode.slow3G);
/// ```
library;

export 'src/network_simulator.dart';
