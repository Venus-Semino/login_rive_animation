import 'dart:math';

import 'package:flutter/foundation.dart';

import '../services/api_service.dart';
import 'catalog.dart';

class PurchaseReceipt {
  const PurchaseReceipt({
    required this.id,
    required this.total,
    required this.units,
  });
  factory PurchaseReceipt.fromJson(Map<String, dynamic> json) {
    if (json['simulated'] != true ||
        json['currency'] != 'MXN' ||
        json['purchaseId'] is! num ||
        json['total'] is! num ||
        json['units'] is! num) {
      throw const FormatException('Confirmación de compra inválida');
    }
    final receipt = PurchaseReceipt(
      id: (json['purchaseId'] as num).toInt(),
      total: (json['total'] as num).toDouble(),
      units: (json['units'] as num).toInt(),
    );
    if (receipt.id < 1 ||
        receipt.units < 1 ||
        !receipt.total.isFinite ||
        receipt.total < 0) {
      throw const FormatException('Confirmación de compra inválida');
    }
    return receipt;
  }
  final int id, units;
  final double total;
}

class CheckoutAttempt {
  CheckoutAttempt(Cart cart)
    : id = _uuid(),
      items = List.unmodifiable(
        cart.lines.map(
          (line) => Map<String, dynamic>.unmodifiable({
            'gameId': line.game.id,
            'quantity': line.quantity,
            'expectedPrice': line.game.price.toStringAsFixed(2),
          }),
        ),
      );
  final String id;
  final List<Map<String, dynamic>> items;
  Map<String, dynamic> toJson() => {'requestId': id, 'items': items};
  static String _uuid() {
    final random = Random.secure();
    final bytes = List.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 15) | 64;
    bytes[8] = (bytes[8] & 63) | 128;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}

/// A retry after a lost response retains exactly the same intent and key.
class CheckoutCoordinator extends ChangeNotifier {
  CheckoutCoordinator(this.cart, this.api);
  final Cart cart;
  final ApiService api;
  CheckoutAttempt? _pending;
  bool busy = false;
  bool get locked => _pending != null;
  Future<PurchaseReceipt?> pay() async {
    if (busy) return null;
    if (_pending == null && cart.count == 0) {
      throw const ApiException('El carrito está vacío.');
    }
    _pending ??= CheckoutAttempt(cart);
    cart.setLocked(true);
    busy = true;
    notifyListeners();
    try {
      final receipt = await api.purchase(_pending!);
      _pending = null;
      cart.setLocked(false);
      cart.clear();
      return receipt;
    } on ApiException catch (error) {
      if (error.statusCode != null &&
          error.statusCode! >= 400 &&
          error.statusCode! < 500) {
        _pending = null;
        cart.setLocked(false);
      }
      rethrow;
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}
