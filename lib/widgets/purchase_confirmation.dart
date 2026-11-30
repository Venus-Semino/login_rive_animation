import 'dart:async';

import 'package:flutter/material.dart';

import '../models/checkout.dart';
import 'login_robot.dart';

class PurchaseConfirmation extends StatefulWidget {
  const PurchaseConfirmation({super.key, required this.receipt});
  final PurchaseReceipt receipt;
  @override
  State<PurchaseConfirmation> createState() => _PurchaseConfirmationState();
}

class _PurchaseConfirmationState extends State<PurchaseConfirmation> {
  final _robot = LoginRobotController();
  Timer? _timer;
  bool _closed = false;
  @override
  void initState() {
    super.initState();
    _robot.succeed();
    _timer = Timer(const Duration(milliseconds: 3500), _close);
  }

  void _close() {
    if (!mounted || _closed) return;
    _closed = true;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 180,
            width: 220,
            child: LoginRobot(controller: _robot),
          ),
          const Text(
            '¡Gracias por tu compra!',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text(
            'Compra simulada #${widget.receipt.id} · \$${widget.receipt.total.toStringAsFixed(2)} MXN',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
    actions: [
      FilledButton(onPressed: _close, child: const Text('Seguir explorando')),
    ],
  );
  @override
  void dispose() {
    _timer?.cancel();
    _robot.dispose();
    super.dispose();
  }
}
