import '../models/product_model.dart';
import '../services/firestore_service.dart';
import 'package:flutter/material.dart';
import '../utils/colors.dart';

class DummyDataSeeder {
  static Future<void> seedProducts(BuildContext context) async {
    final firestoreService = FirestoreService();
    
    // Check if products already exist to avoid duplicates
    final existingProducts = await firestoreService.getProducts().first;
    if (existingProducts.isNotEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Katalog sudah memiliki produk. Batal seeding.'), backgroundColor: AppColors.error),
        );
      }
      return;
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Memulai injeksi dummy data...')),
      );
    }

    final dummyProducts = [
      ProductModel(
        id: '',
        name: 'Sofa Minimalis Modern',
        price: 2500000,
        imageBase64: '',
        description: 'Sofa tiga dudukan berbahan kain katun yang lembut dan nyaman untuk ruang keluarga Anda.',
        category: 'Ruang Tamu',
        stock: 12,
        specifications: {
          'Dimensi': '200 x 80 x 75 cm',
          'Material': 'Fabric, Busa Premium, Kayu Solid'
        },
      ),
      ProductModel(
        id: '',
        name: 'Meja Makan Kayu Jati',
        price: 3200000,
        imageBase64: '',
        description: 'Meja makan bergaya rustic yang elegan, tahan lama dan tahan terhadap goresan.',
        category: 'Ruang Makan',
        stock: 5,
        specifications: {
          'Dimensi': '150 x 90 x 75 cm',
          'Material': 'Kayu Jati Asli'
        },
      ),
      ProductModel(
        id: '',
        name: 'Kursi Kerja Ergonomis',
        price: 1100000,
        imageBase64: '',
        description: 'Kursi kerja dengan penyangga tulang belakang dan pengaturan tinggi hidrolik yang dapat disesuaikan.',
        category: 'Ruang Kerja',
        stock: 20,
        specifications: {
          'Dimensi': '60 x 60 x 110 cm',
          'Material': 'Mesh, Plastik, Besi'
        },
      ),
      ProductModel(
        id: '',
        name: 'Lemari Pakaian 3 Pintu',
        price: 4500000,
        imageBase64: '',
        description: 'Lemari pakaian luas dengan cermin besar, rak yang bisa disesuaikan, dan gantungan baju.',
        category: 'Kamar Tidur',
        stock: 8,
        specifications: {
          'Dimensi': '180 x 60 x 200 cm',
          'Material': 'Kayu Mahoni, Kaca'
        },
      ),
      ProductModel(
        id: '',
        name: 'Rak Buku Sudut Minimalis',
        price: 750000,
        imageBase64: '',
        description: 'Rak buku estetis yang cocok diletakkan di sudut ruangan. Menyimpan banyak koleksi buku dan hiasan.',
        category: 'Ruang Keluarga',
        stock: 3,
        specifications: {
          'Dimensi': '40 x 40 x 150 cm',
          'Material': 'MDF, Rangka Besi'
        },
      ),
    ];

    try {
      for (var product in dummyProducts) {
        await firestoreService.addProduct(product);
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Berhasil menyuntikkan dummy data produk.')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal seeding data: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }
}
