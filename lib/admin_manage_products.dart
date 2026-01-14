import 'dart:io'; // Import untuk tipe File
import 'package:flutter/material.dart';
import 'products_add.dart';
import 'products_edit.dart';
import 'products_detail.dart'; // Import halaman detail

// Import Product model dari dashboard_screen
class Product {
  final String id;
  final String name;
  final String description;
  final int price;
  final String imageAsset;
  final String type;
  final File? imageFile;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageAsset,
    required this.type,
    this.imageFile, // Tambahkan parameter opsional
  });
}

class AdminManageProductsScreen extends StatefulWidget {
  const AdminManageProductsScreen({super.key});

  @override
  State<AdminManageProductsScreen> createState() =>
      _AdminManageProductsScreenState();
}

class _AdminManageProductsScreenState extends State<AdminManageProductsScreen> {
  List<Product> products = [
    Product(
      id: '1',
      name: 'Es Teh',
      description: 'Es teh segar dengan rasa khusus Warung Ajib',
      price: 5000,
      imageAsset: 'assets/images/es_teh_ajib.png',
      type: 'minuman',
      imageFile: null,
    ),
    Product(
      id: '2',
      name: 'Lumpia',
      description: 'Lumpia goreng isi sayuran fresh',
      price: 8000,
      imageAsset: 'assets/images/lumpia.png',
      type: 'makanan',
      imageFile: null,
    ),
    Product(
      id: '3',
      name: 'Jajanan Tradisional',
      description:
          'Aneka jajanan tradisional dengan rasa autentik dan lezat.',
      price: 3000,
      imageAsset: 'assets/images/jajanan.png',
      type: 'makanan',
      imageFile: null,
    ),
    Product(
      id: '4',
      name: 'Es Buah',
      description: 'Campuran aneka buah segar',
      price: 4000,
      imageAsset: 'assets/images/minuman.png',
      type: 'minuman',
      imageFile: null,
    ),
    Product(
      id: '5',
      name: 'Martabak Telur',
      description: 'Martabak telur isi daging dan sayuran',
      price: 12000,
      imageAsset: 'assets/images/martabak.png',
      type: 'makanan',
      imageFile: null,
    ),
    Product(
      id: '6',
      name: 'Sate Ayam',
      description: 'Sate ayam dengan bumbu kacang spesial',
      price: 15000,
      imageAsset: 'assets/images/sate.png',
      type: 'makanan',
      imageFile: null,
    ),
    Product(
      id: '7',
      name: 'Nasi Goreng',
      description: 'Nasi goreng spesial Warung Ajib',
      price: 10000,
      imageAsset: 'assets/images/nasgor.png',
      type: 'makanan',
      imageFile: null,
    ),
    Product(
      id: '8',
      name: 'Es Jeruk',
      description: 'Es jeruk segar manis asam',
      price: 4000,
      imageAsset: 'assets/images/es_jeruk.png',
      type: 'minuman',
      imageFile: null,
    ),
  ];
  
  final TextEditingController _searchController = TextEditingController();

  // Fungsi untuk menghapus produk
  void _deleteProduct(Product product) {
    setState(() {
      products.removeWhere((p) => p.id == product.id);
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Produk ${product.name} berhasil dihapus'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _navigateToProductDetail(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailScreen(
          product: product,
          onDelete: () => _deleteProduct(product),
        ),
      ),
    ).then((_) {
      // Refresh UI setelah kembali dari detail
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Produk'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari produk...',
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

          // Product List
          Expanded(
            child: ListView.builder(
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];

                // Filter berdasarkan search
                if (_searchController.text.isNotEmpty &&
                    !product.name
                        .toLowerCase()
                        .contains(_searchController.text.toLowerCase())) {
                  return const SizedBox.shrink();
                }

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: InkWell(
                    onTap: () => _navigateToProductDetail(product),
                    child: ListTile(
                      leading: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.grey[200],
                          image: product.imageFile != null
                              ? DecorationImage(
                                  image: FileImage(product.imageFile!),
                                  fit: BoxFit.cover,
                                )
                              : (product.imageAsset.isNotEmpty
                                  ? DecorationImage(
                                      image: AssetImage(product.imageAsset),
                                      fit: BoxFit.cover,
                                    )
                                  : null),
                        ),
                        child: product.imageFile == null && product.imageAsset.isEmpty
                            ? const Icon(Icons.fastfood, color: Colors.grey)
                            : null,
                      ),
                      title: Text(product.name),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Rp ${product.price}',
                            style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: product.type == 'makanan'
                                  ? Colors.orange.withOpacity(0.1)
                                  : Colors.blue.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              product.type == 'makanan'
                                  ? 'Makanan'
                                  : 'Minuman',
                              style: TextStyle(
                                fontSize: 12,
                                color: product.type == 'makanan'
                                    ? Colors.orange
                                    : Colors.blue,
                                fontWeight: FontWeight.bold,
                            ),
                            ),
                          ),
                          // Tampilkan indikator gambar dari perangkat
                          if (product.imageFile != null)
                            Container(
                              margin: const EdgeInsets.only(top: 4),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.green.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.photo_camera,
                                    size: 10,
                                    color: Colors.green[700],
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Gambar dari perangkat',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.green[700],
                                    ),
                                  ),
                                ],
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
                                builder: (context) => ProductsEditScreen(
                                  product: product,
                                  onProductUpdated: (updatedProduct) {
                                    setState(() {
                                      final index = products.indexWhere(
                                          (p) => p.id == updatedProduct.id);
                                      if (index != -1) {
                                        products[index] = updatedProduct;
                                      }
                                    });
                                  },
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      // FLOATING ACTION BUTTON UNTUK TAMBAH PRODUK
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProductsAddScreen(
                onProductAdded: (newProduct) {
                  setState(() {
                    products.add(newProduct);
                  });
                },
              ),
            ),
          );
          setState(() {}); // Refresh UI setelah kembali
        },
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}