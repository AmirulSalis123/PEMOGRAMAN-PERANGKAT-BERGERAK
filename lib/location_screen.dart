import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert'; // Tambahkan import ini
import 'edit_location.dart';
import 'add_location.dart';

// Model alamat
class Address {
  final String id;
  String name;
  String phone;
  String address;
  String region;
  bool isSelected;

  Address({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    required this.region,
    this.isSelected = false,
  });

  Address copyWith({
    String? id,
    String? name,
    String? phone,
    String? address,
    String? region,
    bool? isSelected,
  }) {
    return Address(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      region: region ?? this.region,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}

// Fungsi untuk mengubah Address menjadi Map
Map<String, dynamic> addressToMap(Address address) {
  return {
    'id': address.id,
    'name': address.name,
    'phone': address.phone,
    'address': address.address,
    'region': address.region,
    'isSelected': address.isSelected,
  };
}

// Fungsi untuk mengubah Map menjadi Address
Address mapToAddress(Map<String, dynamic> map) {
  return Address(
    id: map['id'] ?? '',
    name: map['name'] ?? '',
    phone: map['phone'] ?? '',
    address: map['address'] ?? '',
    region: map['region'] ?? '',
    isSelected: map['isSelected'] ?? false,
  );
}

// Global data alamat - DIMULAI DENGAN KOSONG
List<Address> addresses = [];

// Fungsi untuk menyimpan semua alamat ke SharedPreferences
Future<void> saveAllAddresses() async {
  final prefs = await SharedPreferences.getInstance();
  final addressesJson = addresses.map((address) => addressToMap(address)).toList();
  await prefs.setString('all_addresses', jsonEncode(addressesJson));
}

// Fungsi untuk memuat semua alamat dari SharedPreferences
Future<void> loadAllAddresses() async {
  final prefs = await SharedPreferences.getInstance();
  final addressesJson = prefs.getString('all_addresses');
  
  if (addressesJson != null && addressesJson.isNotEmpty) {
    final List<dynamic> decoded = jsonDecode(addressesJson);
    addresses = decoded.map((item) => mapToAddress(Map<String, dynamic>.from(item))).toList();
  }
}

// Fungsi untuk mengupdate state
void selectAddress(String id) {
  for (var address in addresses) {
    address.isSelected = address.id == id;
  }
  // Simpan perubahan ke SharedPreferences
  saveAllAddresses();
}

void addNewAddress(Address newAddress) {
  // Jika ini alamat pertama, otomatis pilih
  if (addresses.isEmpty) {
    newAddress.isSelected = true;
  }
  addresses.add(newAddress);
  // Simpan ke SharedPreferences
  saveAllAddresses();
}

void updateAddress(String id, Address updatedAddress) {
  final index = addresses.indexWhere((address) => address.id == id);
  if (index != -1) {
    addresses[index] = updatedAddress;
    // Simpan ke SharedPreferences
    saveAllAddresses();
  }
}

void deleteAddress(String id) {
  // Cek apakah alamat yang akan dihapus sedang dipilih
  final wasSelected = addresses.firstWhere((address) => address.id == id).isSelected;
  addresses.removeWhere((address) => address.id == id);

  // Jika alamat yang dihapus adalah yang terpilih dan masih ada alamat lain
  if (wasSelected && addresses.isNotEmpty) {
    addresses.first.isSelected = true;
  }
  
  // Simpan ke SharedPreferences
  saveAllAddresses();
}

class LocationScreen extends StatefulWidget {
  final bool fromProfile; // Parameter baru untuk menentukan asal navigasi
  
  const LocationScreen({
    super.key,
    this.fromProfile = false, // Default false (dari payment)
  });

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAddressesOnStart();
  }

  // Fungsi untuk memuat alamat saat pertama kali halaman dibuka
  Future<void> _loadAddressesOnStart() async {
    await loadAllAddresses();
    setState(() {
      _isLoading = false;
    });
  }

  // Tambahkan fungsi untuk menyimpan alamat yang dipilih ke SharedPreferences
  Future<void> _saveSelectedAddress(Address address) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('customer_name', address.name);
    await prefs.setString('customer_phone', address.phone);
    await prefs.setString('delivery_address', address.address);
    await prefs.setString('customer_region', address.region);
  }

  // Fungsi untuk menghapus data alamat dari SharedPreferences
  Future<void> _clearAddressData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('customer_name');
    await prefs.remove('customer_phone');
    await prefs.remove('delivery_address');
    await prefs.remove('customer_region');
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        // HANYA JUDUL YANG BERBEDA berdasarkan asal navigasi
        title: Text(widget.fromProfile ? 'Alamat Saya' : 'Pilih Alamat'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Kembali ke PaymentScreen dengan membawa data alamat yang dipilih
            if (addresses.isNotEmpty) {
              // Cari alamat yang sedang dipilih
              final selectedAddress = addresses.firstWhere(
                (address) => address.isSelected,
                orElse: () => addresses.first,
              );

              // Kembali dengan membawa data alamat yang dipilih
              Navigator.pop(context, {
                'name': selectedAddress.name,
                'phone': selectedAddress.phone,
                'address': selectedAddress.address,
                'region': selectedAddress.region,
              });
            } else {
              // Jika tidak ada alamat, kembali tanpa data
              Navigator.pop(context);
            }
          },
        ),
      ),
      body: Container(
        color: Colors.grey[100],
        child: addresses.isEmpty
            ? _buildEmptyState()
            : ListView(
                padding: const EdgeInsets.only(top: 16),
                children: [
                  for (int i = 0; i < addresses.length; i++)
                    _buildAddressCard(
                      address: addresses[i],
                      index: i,
                      isLast: i == addresses.length - 1,
                    ),
                  _buildAddButton(),
                ],
              ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.location_on_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 20),
          const Text(
            'Belum Ada Alamat',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 10),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'Tambahkan alamat pengiriman untuk melanjutkan',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ),
          const SizedBox(height: 30),
          _buildAddButton(),
        ],
      ),
    );
  }

  Widget _buildAddButton() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: ElevatedButton(
        onPressed: () async {
          final newAddressData = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddLocationScreen(),
            ),
          );

          if (newAddressData != null) {
            setState(() {
              final newAddress = Address(
                id: newAddressData['id'],
                name: newAddressData['name'],
                phone: newAddressData['phone'],
                address: newAddressData['address'],
                region: newAddressData['region'],
                isSelected: addresses.isEmpty, // Pilih jika ini alamat pertama
              );

              addNewAddress(newAddress);

              // Jika ini alamat pertama atau satu-satunya, simpan ke SharedPreferences
              if (newAddress.isSelected) {
                _saveSelectedAddress(newAddress);
              }
            });
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_circle_outline,
              color: Colors.blue,
              size: 20,
            ),
            const SizedBox(width: 8),
            const Text(
              'Tambah Alamat Baru',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressCard({
    required Address address,
    required int index,
    required bool isLast,
  }) {
    return GestureDetector(
      onTap: () async {
        // Selalu set alamat ini sebagai dipilih, bahkan jika sudah dipilih sebelumnya
        setState(() {
          selectAddress(address.id);
        });

        // Simpan alamat yang dipilih ke SharedPreferences
        await _saveSelectedAddress(address);

        // Tunggu sebentar agar user bisa melihat perubahan radio button
        await Future.delayed(const Duration(milliseconds: 300));

        // Kembali ke halaman sebelumnya dengan membawa data alamat
        if (mounted) {
          Navigator.pop(context, {
            'name': address.name,
            'phone': address.phone,
            'address': address.address,
            'region': address.region,
          });
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  Container(
                    margin: const EdgeInsets.only(right: 12),
                    child: address.isSelected
                        ? Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.blue,
                                width: 2,
                              ),
                            ),
                            child: Container(
                              width: 12,
                              height: 12,
                              margin: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.blue,
                                shape: BoxShape.circle,
                              ),
                            ),
                          )
                        : Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.grey,
                                width: 2,
                              ),
                            ),
                          ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          address.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          address.phone,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Tombol Ubah seperti semula - KEMBALI KE TEXT BUTTON
                  TextButton(
                    onPressed: () async {
                      // Navigasi ke halaman edit alamat
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EditLocationScreen(
                            address: address,
                          ),
                        ),
                      );
                      
                      // Jika ada alamat yang diupdate
                      if (result != null && result is Address) {
                        setState(() {
                          updateAddress(address.id, result);
                          
                          // Jika alamat yang diupdate sedang dipilih, simpan ke SharedPreferences
                          if (address.isSelected) {
                            _saveSelectedAddress(result);
                          }
                        });
                      }
                      // Jika hasilnya adalah sinyal untuk menghapus
                      else if (result != null && result['action'] == 'delete') {
                        setState(() {
                          final wasSelected = address.isSelected;
                          deleteAddress(address.id);
                          
                          // Jika alamat yang dihapus sedang dipilih, hapus data dari SharedPreferences
                          if (wasSelected && addresses.isEmpty) {
                            _clearAddressData();
                          } else if (wasSelected && addresses.isNotEmpty) {
                            // Jika masih ada alamat lain, simpan alamat yang baru dipilih
                            _saveSelectedAddress(addresses.firstWhere((a) => a.isSelected));
                          }
                        });
                      }
                    },
                    child: Text(
                      'Ubah',
                      style: TextStyle(
                        color: Colors.grey[700], // Warna grey
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(52, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    address.address,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    address.region,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            if (!isLast)
              const Divider(
                height: 1,
                thickness: 1,
                color: Colors.grey,
              ),
          ],
        ),
      ),
    );
  }
}