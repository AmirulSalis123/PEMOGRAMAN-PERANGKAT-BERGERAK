import 'package:flutter/material.dart';
import 'customer_add.dart';
import 'customer_edit.dart';
import 'customer_detail.dart';

class Customer {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String address;
  final int totalOrders;
  final DateTime joinedDate;
  final String password; // Ubah menjadi required

  Customer({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.totalOrders,
    required this.joinedDate,
    required this.password, // Tambahkan required
  });
}

class AdminManageCustomersScreen extends StatefulWidget {
  const AdminManageCustomersScreen({super.key});

  @override
  State<AdminManageCustomersScreen> createState() => _AdminManageCustomersScreenState();
}

class _AdminManageCustomersScreenState extends State<AdminManageCustomersScreen> {
  List<Customer> customers = [
    Customer(
      id: '1',
      name: 'Budi Santoso',
      email: 'budi@gmail.com',
      phone: '081234567890',
      address: 'Jl. Merdeka No. 123, Jakarta',
      totalOrders: 15,
      joinedDate: DateTime.now().subtract(const Duration(days: 120)),
      password: 'password123', // Tambahkan password
    ),
    Customer(
      id: '2',
      name: 'Siti Aminah',
      email: 'siti@gmail.com',
      phone: '081298765432',
      address: 'Jl. Sudirman No. 45, Bandung',
      totalOrders: 8,
      joinedDate: DateTime.now().subtract(const Duration(days: 90)),
      password: 'siti12345',
    ),
    Customer(
      id: '3',
      name: 'Ahmad Fauzi',
      email: 'ahmad@gmail.com',
      phone: '081311223344',
      address: 'Jl. Gatot Subroto No. 67, Surabaya',
      totalOrders: 22,
      joinedDate: DateTime.now().subtract(const Duration(days: 75)),
      password: 'ahmad2023',
    ),
    Customer(
      id: '4',
      name: 'Rina Melati',
      email: 'rina@gmail.com',
      phone: '081344556677',
      address: 'Jl. Thamrin No. 89, Yogyakarta',
      totalOrders: 5,
      joinedDate: DateTime.now().subtract(const Duration(days: 60)),
      password: 'rina5678',
    ),
    Customer(
      id: '5',
      name: 'Dewi Sartika',
      email: 'dewi@gmail.com',
      phone: '081377889900',
      address: 'Jl. Diponegoro No. 12, Semarang',
      totalOrders: 18,
      joinedDate: DateTime.now().subtract(const Duration(days: 45)),
      password: 'dewi4567',
    ),
    Customer(
      id: '6',
      name: 'Agus Supriyadi',
      email: 'agus@gmail.com',
      phone: '081300112233',
      address: 'Jl. Hayam Wuruk No. 34, Malang',
      totalOrders: 11,
      joinedDate: DateTime.now().subtract(const Duration(days: 30)),
      password: 'agus7890',
    ),
    Customer(
      id: '7',
      name: 'Maya Indah',
      email: 'maya@gmail.com',
      phone: '081322334455',
      address: 'Jl. Ahmad Yani No. 56, Bali',
      totalOrders: 7,
      joinedDate: DateTime.now().subtract(const Duration(days: 20)),
      password: 'maya2024',
    ),
    Customer(
      id: '8',
      name: 'Hendra Kurniawan',
      email: 'hendra@gmail.com',
      phone: '081355667788',
      address: 'Jl. Sisingamangaraja No. 78, Medan',
      totalOrders: 25,
      joinedDate: DateTime.now().subtract(const Duration(days: 15)),
      password: 'hendra123',
    ),
    Customer(
      id: '9',
      name: 'Linda Wati',
      email: 'linda@gmail.com',
      phone: '081388990011',
      address: 'Jl. Juanda No. 90, Makassar',
      totalOrders: 3,
      joinedDate: DateTime.now().subtract(const Duration(days: 10)),
      password: 'linda456',
    ),
    Customer(
      id: '10',
      name: 'Rudi Hartono',
      email: 'rudi@gmail.com',
      phone: '081399001122',
      address: 'Jl. Pahlawan No. 23, Palembang',
      totalOrders: 14,
      joinedDate: DateTime.now().subtract(const Duration(days: 5)),
      password: 'rudi789',
    ),
  ];
  
  final TextEditingController _searchController = TextEditingController();

  void _addCustomer(Customer newCustomer) {
    setState(() {
      customers.add(newCustomer);
    });
    Navigator.pop(context);
  }

  void _updateCustomer(Customer updatedCustomer) {
    setState(() {
      final index = customers.indexWhere((c) => c.id == updatedCustomer.id);
      if (index != -1) {
        customers[index] = updatedCustomer;
      }
    });
    Navigator.pop(context);
  }

  void _deleteCustomer(Customer customer) {
    // Hapus langsung tanpa konfirmasi (karena sudah ada di detail screen)
    setState(() {
      customers.removeWhere((c) => c.id == customer.id);
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Customer ${customer.name} berhasil dihapus'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<Customer> filteredCustomers = customers.where((customer) {
      if (_searchController.text.isNotEmpty) {
        final search = _searchController.text.toLowerCase();
        return customer.name.toLowerCase().contains(search) ||
               customer.email.toLowerCase().contains(search) ||
               customer.phone.contains(search);
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Customer'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari Customer...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      )
                    : null,
              ),
              onChanged: (value) {
                setState(() {});
              },
            ),
          ),
          
          Expanded(
            child: ListView.builder(
              itemCount: filteredCustomers.length,
              itemBuilder: (context, index) {
                final customer = filteredCustomers[index];
                
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: ListTile(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CustomerDetailScreen(
                            customer: customer,
                            // Kirim callback untuk delete
                            onDelete: () => _deleteCustomer(customer),
                          ),
                        ),
                      );
                    },
                    leading: CircleAvatar(
                      backgroundColor: Colors.orange,
                      child: Text(
                        customer.name[0].toUpperCase(),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(customer.name),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(customer.email),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: customer.totalOrders > 10
                                ? Colors.green.withOpacity(0.1)
                                : Colors.green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '${customer.totalOrders} pesanan',
                            style: TextStyle(
                              fontSize: 12,
                              color: customer.totalOrders > 10
                                  ? Colors.green
                                  : Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    trailing: PopupMenuButton(
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit, size: 20),
                              SizedBox(width: 8),
                              Text('Edit'),
                            ],
                          ),
                        ),
                      ],
                      onSelected: (value) {
                        if (value == 'edit') {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CustomerEditScreen(
                                customer: customer,
                                onUpdate: _updateCustomer,
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CustomerAddScreen(onAdd: _addCustomer),
            ),
          );
        },
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}