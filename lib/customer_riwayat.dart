import 'package:flutter/material.dart';
import 'admin_manage_customers.dart';

class CustomerRiwayatScreen extends StatelessWidget {
  final Customer customer;
  
  const CustomerRiwayatScreen({super.key, required this.customer});

  // Data dummy riwayat pesanan
  List<Map<String, dynamic>> get _riwayatPesanan {
    return [
      {
        'id': 'ORD-001',
        'tanggal': DateTime(2024, 1, 15),
        'total': 250000,
        'status': 'Selesai',
        'items': ['Nasi Goreng Spesial', 'Es Teh Manis', 'Lumpia']
      },
      {
        'id': 'ORD-002',
        'tanggal': DateTime(2024, 1, 10),
        'total': 180000,
        'status': 'Selesai',
        'items': ['Mie Goreng', 'Jus Jeruk']
      },
      {
        'id': 'ORD-003',
        'tanggal': DateTime(2024, 1, 5),
        'total': 320000,
        'status': 'Dibatalkan',
        'items': ['Ayam Goreng', 'Nasi Putih', 'Sayur Asem', 'Es Cendol']
      },
      {
        'id': 'ORD-004',
        'tanggal': DateTime(2024, 1, 2),
        'total': 150000,
        'status': 'Selesai',
        'items': ['Soto Ayam', 'Teh Hangat']
      },
      {
        'id': 'ORD-005',
        'tanggal': DateTime(2023, 12, 28),
        'total': 420000,
        'status': 'Selesai',
        'items': ['Paket Keluarga A', 'Es Buah']
      },
      {
        'id': 'ORD-006',
        'tanggal': DateTime(2023, 12, 20),
        'total': 95000,
        'status': 'Selesai',
        'items': ['Bakso Special', 'Es Teh']
      },
      {
        'id': 'ORD-007',
        'tanggal': DateTime(2023, 12, 15),
        'total': 275000,
        'status': 'Selesai',
        'items': ['Ikan Bakar', 'Nasi Putih', 'Lalapan', 'Es Jeruk']
      },
      {
        'id': 'ORD-008',
        'tanggal': DateTime(2023, 12, 10),
        'total': 185000,
        'status': 'Selesai',
        'items': ['Gado-gado', 'Kerupuk', 'Es Teh']
      },
    ];
  }

  @override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: const Text('Riwayat Pesanan'),
      backgroundColor: Colors.blue,
      foregroundColor: Colors.white,
    ),
    body: Column(
      children: [
        // Filter dan pencarian
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Cari Pesanan...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Daftar riwayat pesanan
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 16),
            itemCount: _riwayatPesanan.length,
            itemBuilder: (context, index) {
              final pesanan = _riwayatPesanan[index];
              return _buildPesananCard(pesanan);
            },
          ),
        ),
      ],
    ),
  );
}

  Widget _buildPesananCard(Map<String, dynamic> pesanan) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  pesanan['id'],
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            const Text(
              'Item Pesanan :',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 8),
            
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: (pesanan['items'] as List<String>)
                  .map((item) => Chip(
                        label: Text(item),
                        backgroundColor: Colors.blue[50],
                        labelStyle: const TextStyle(fontSize: 12),
                      ))
                  .toList(),
            ),
            
            const SizedBox(height: 12),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total :',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
                Text(
                  'Rp ${pesanan['total'].toString().replaceAllMapped(
                    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                    (Match m) => '${m[1]}.',
                  )}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}