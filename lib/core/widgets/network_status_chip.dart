import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

/// Chip pill que muestra Online/Offline según la conectividad del dispositivo.
class NetworkStatusChip extends StatefulWidget {
  const NetworkStatusChip({super.key, this.padding});

  final EdgeInsetsGeometry? padding;

  /// Verde tipo Material / iOS (menos neón que #4ADE80).
  static const Color onlineFg = Color(0xFF16A34A);
  static const Color offlineFg = Color(0xFF6B7280);

  @override
  State<NetworkStatusChip> createState() => _NetworkStatusChipState();
}

class _NetworkStatusChipState extends State<NetworkStatusChip> {
  bool _isOnline = true;
  StreamSubscription<ConnectivityResult>? _connectivitySub;

  @override
  void initState() {
    super.initState();
    _initConnectivity();
  }

  Future<void> _initConnectivity() async {
    final result = await Connectivity().checkConnectivity();
    _applyResult(result);
    _connectivitySub = Connectivity().onConnectivityChanged.listen(_applyResult);
  }

  void _applyResult(ConnectivityResult result) {
    final online = result != ConnectivityResult.none;
    if (!mounted || _isOnline == online) return;
    setState(() => _isOnline = online);
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isOnline = _isOnline;

    return Padding(
      padding: widget.padding ?? const EdgeInsets.only(right: 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isOnline ? NetworkStatusChip.onlineFg : NetworkStatusChip.offlineFg,
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isOnline ? Icons.wifi : Icons.wifi_off,
              color: isOnline ? NetworkStatusChip.onlineFg : NetworkStatusChip.offlineFg,
              size: 16,
            ),
            /*
            const SizedBox(width: 6),
            Text(
              isOnline ? 'Online' : 'Offline',
              style: TextStyle(
                color: isOnline ? NetworkStatusChip.onlineFg : NetworkStatusChip.offlineFg,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            */
          ],
        ),
      ),
    );
  }
}
