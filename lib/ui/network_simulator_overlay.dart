import 'package:flutter/material.dart';

import '../core/controller.dart';
import 'network_simulator_panel.dart';
import 'network_simulator_theme.dart';

/// Floating debug bubble + panel that sits on top of the host app.
///
/// Tap the bubble to open or close the simulator without leaving the current
/// screen. Drag the bubble to move it. This is the recommended debug entry
/// point so HTTP calls can be tested while the tunnel controls stay visible.
class NetworkSimulatorOverlay extends StatefulWidget {
  /// Wraps [child] with a draggable simulator bubble.
  const NetworkSimulatorOverlay({
    super.key,
    required this.child,
    required this.controller,
  });

  /// Host app content shown underneath the bubble.
  final Widget child;

  /// Controller that owns tunnel state and shaping config.
  final NetworkSimulatorController controller;

  @override
  State<NetworkSimulatorOverlay> createState() => _NetworkSimulatorOverlayState();
}

class _NetworkSimulatorOverlayState extends State<NetworkSimulatorOverlay> {
  bool _panelOpen = false;
  Offset _bubbleOffset = const Offset(24, 120);

  void _togglePanel() {
    setState(() => _panelOpen = !_panelOpen);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_panelOpen)
          Positioned.fill(
            child: GestureDetector(
              onTap: _togglePanel,
              child: ColoredBox(
                color: Colors.black.withValues(alpha: 0.35),
              ),
            ),
          ),
        if (_panelOpen)
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: Theme(
              data: NetworkSimulatorTheme.dark(),
              child: Material(
                color: NetworkSimulatorTheme.background,
                elevation: 12,
                borderRadius: BorderRadius.circular(24),
                clipBehavior: Clip.antiAlias,
                child: SizedBox(
                  height: MediaQuery.sizeOf(context).height * 0.62,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.wifi_tethering_rounded,
                              color: NetworkSimulatorTheme.accentSoft,
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'Network Simulator',
                                style: TextStyle(
                                  color: NetworkSimulatorTheme.textPrimary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: _togglePanel,
                              icon: const Icon(Icons.close_rounded),
                              color: NetworkSimulatorTheme.textMuted,
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: NetworkSimulatorPanel(
                          controller: widget.controller,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        Positioned(
          left: _bubbleOffset.dx,
          top: _bubbleOffset.dy,
          child: GestureDetector(
            onPanUpdate: (details) {
              final size = MediaQuery.sizeOf(context);
              setState(() {
                _bubbleOffset = Offset(
                  (_bubbleOffset.dx + details.delta.dx).clamp(8, size.width - 64),
                  (_bubbleOffset.dy + details.delta.dy).clamp(
                    8,
                    size.height - 64,
                  ),
                );
              });
            },
            onTap: _togglePanel,
            child: Material(
              color: _panelOpen
                  ? NetworkSimulatorTheme.accent
                  : NetworkSimulatorTheme.surfaceHigh,
              shape: const CircleBorder(),
              elevation: 8,
              child: const SizedBox(
                width: 56,
                height: 56,
                child: Icon(
                  Icons.wifi_tethering_rounded,
                  color: NetworkSimulatorTheme.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
