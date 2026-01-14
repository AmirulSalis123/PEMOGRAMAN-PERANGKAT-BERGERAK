import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DeliveryScreen extends StatefulWidget {
  final String? selectedShipping;
  final double? shippingCost;
  final bool? freeShipping;

  const DeliveryScreen({
    super.key,
    this.selectedShipping,
    this.shippingCost,
    this.freeShipping,
  });

  @override
  State<DeliveryScreen> createState() => _DeliveryScreenState();
}

class _DeliveryScreenState extends State<DeliveryScreen> {
  String _selectedShipping = '';
  double _shippingCost = 0;
  bool _freeShipping = false;

  @override
  void initState() {
    super.initState();
    // Inisialisasi dengan nilai yang diterima dari payment screen
    if (widget.selectedShipping != null && widget.selectedShipping!.isNotEmpty) {
      _selectedShipping = widget.selectedShipping!;
      _shippingCost = widget.shippingCost ?? 0;
      _freeShipping = widget.freeShipping ?? false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Opsi Pengiriman'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Container(
        color: Colors.grey[100],
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildShippingOption(
                    title: 'Prioritas - 28 menit',
                    cost: 15000,
                    selected: _selectedShipping == 'Prioritas - 28 menit',
                    freeShipping: false,
                  ),
                  const SizedBox(height: 12),
                  _buildShippingOption(
                    title: 'Standar - 38 menit',
                    cost: 10000,
                    selected: _selectedShipping == 'Standar - 38 menit',
                    freeShipping: false,
                  ),
                  const SizedBox(height: 12),
                  _buildShippingOption(
                    title: 'Hemat - 50 Menit',
                    cost: 5000,
                    selected: _selectedShipping == 'Hemat - 50 Menit',
                    freeShipping: true,
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Colors.grey[300]!)),
              ),
              child: ElevatedButton(
                onPressed: _selectedShipping.isEmpty
                    ? null
                    : () {
                        // Kembalikan data yang dipilih sebagai Map
                        Navigator.pop(context, {
                          'selectedShipping': _selectedShipping,
                          'shippingCost': _shippingCost,
                          'freeShipping': _freeShipping,
                        });
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _selectedShipping.isEmpty
                      ? Colors.grey[400]
                      : Colors.blue,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                child: Text(
                  _selectedShipping.isEmpty
                      ? 'Konfirmasi'
                      : 'Konfirmasi',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShippingOption({
    required String title,
    required double cost,
    required bool selected,
    required bool freeShipping,
  }) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedShipping = title;
          _shippingCost = cost;
          _freeShipping = freeShipping;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: selected ? Colors.blue : Colors.grey[300]!,
            width: selected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? Colors.blue : Colors.grey[400]!,
                  width: 2,
                ),
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.blue,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.blue : Colors.grey[800],
                    ),
                  ),
                ],
              ),
            ),
            Text(
              _formatRupiah(cost),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatRupiah(double amount) {
    final format = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    );
    return format.format(amount);
  }
}