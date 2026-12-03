import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/restaurant_store.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../widgets/app_text_styles.dart';
import '../widgets/custom_text_field.dart';
import 'login_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _firestore = FirestoreService();

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar', style: AppTextStyles.heading2),
        content: const Text('Yakin ingin keluar dari akun admin?',
            style: AppTextStyles.body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal', style: AppTextStyles.caption),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Keluar',
                style: AppTextStyles.bodyBold.copyWith(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await AuthService().logout();
    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
    );
  }

  void _showCreatedAccountDialog({
    required String restaurantId,
    required String restaurantName,
    required String priceRange,
    required String email,
    required String password,
  }) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Restoran & Akun Dibuat',
            style: AppTextStyles.heading2),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Restoran "$restaurantName" ($restaurantId) dan akun Admin Resto berhasil dibuat di Firebase.',
              style: AppTextStyles.body,
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFFFF6B00).withValues(alpha: 0.35),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Range Harga: $priceRange', style: AppTextStyles.body),
                  const SizedBox(height: 6),
                  const Text('Email Admin Resto:', style: AppTextStyles.caption),
                  SelectableText(email, style: AppTextStyles.bodyBold),
                  const SizedBox(height: 6),
                  const Text('Password:', style: AppTextStyles.caption),
                  SelectableText(password, style: AppTextStyles.bodyBold),
                ],
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6B00),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Tutup', style: AppTextStyles.button),
          ),
        ],
      ),
    );
  }

  void _showRestaurantDialog({
    RestaurantMap? restaurant,
    int? predictedNextNumber,
  }) {
    final isEditing = restaurant != null;
    final nameController =
    TextEditingController(text: restaurant?['name'] ?? '');
    bool isSaving = false;

    const List<String> categoryOptions = [
      'Nusantara',
      'Western',
      'Asian',
      'Healthy',
    ];

    String selectedCategory = categoryOptions.firstWhere(
          (cat) =>
      cat.toLowerCase() ==
          (restaurant?['category'] ?? '').toString().trim().toLowerCase(),
      orElse: () => 'Nusantara',
    );

    // Jumlah baris menu mengikuti data yang ada (restoran baru mulai dari 5 baris kosong)
    final List<dynamic> existingMenus = restaurant?['menus'] ?? [];
    final List<TextEditingController> menuNameControllers = [];
    final List<TextEditingController> menuPriceControllers = [];

    final initialCount = existingMenus.isNotEmpty ? existingMenus.length : 5;
    for (int i = 0; i < initialCount; i++) {
      menuNameControllers.add(TextEditingController(
        text: i < existingMenus.length
            ? existingMenus[i]['name'].toString()
            : '',
      ));
      menuPriceControllers.add(TextEditingController(
        text: i < existingMenus.length
            ? existingMenus[i]['price'].toString()
            : '',
      ));
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text(
              isEditing ? 'Edit Restoran & Menu' : 'Tambah Restoran & Menu Baru',
              style: AppTextStyles.heading2,
            ),
            content: SizedBox(
              width: 420,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomTextField(
                      controller: nameController,
                      labelText: 'Nama Restoran',
                      outlined: true,
                    ),
                    if (!isEditing) ...[
                      const SizedBox(height: 10),
                      ValueListenableBuilder<TextEditingValue>(
                        valueListenable: nameController,
                        builder: (context, value, _) {
                          final previewNum = predictedNextNumber ?? 1;
                          final previewEmail =
                              AuthService.buildAdminRestoEmail(
                            value.text,
                            fallbackNumber: previewNum,
                          );
                          final previewPass =
                              AuthService.buildAdminRestoPassword(previewNum);
                          final previewId =
                              FirestoreService.formatRestaurantId(previewNum);
                          return Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Akun Admin Resto Otomatis ($previewId):',
                                  style: AppTextStyles.caption.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Email: $previewEmail',
                                  style: AppTextStyles.caption
                                      .copyWith(fontSize: 12),
                                ),
                                Text(
                                  'Password: $previewPass',
                                  style: AppTextStyles.caption
                                      .copyWith(fontSize: 12),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedCategory,
                      style: AppTextStyles.body,
                      decoration: InputDecoration(
                        labelText: 'Kategori Kuliner',
                        labelStyle: AppTextStyles.body,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: categoryOptions.map((cat) {
                        return DropdownMenuItem<String>(
                          value: cat,
                          child: Text(cat),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() => selectedCategory = val);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    Text(
                      'Daftar Menu Hidangan (${menuNameControllers.length} menu):',
                      style: AppTextStyles.bodyBold,
                    ),
                    const SizedBox(height: 10),
                    ...List.generate(menuNameControllers.length, (index) {
                      return Padding(
                        key: ObjectKey(menuNameControllers[index]),
                        padding: const EdgeInsets.only(bottom: 10.0),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: CustomTextField(
                                controller: menuNameControllers[index],
                                labelText: 'Menu ${index + 1}',
                                outlined: true,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 2,
                              child: CustomTextField(
                                controller: menuPriceControllers[index],
                                labelText: 'Harga (Rp)',
                                keyboardType: TextInputType.number,
                                outlined: true,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Hapus menu',
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.remove_circle_outline,
                                  color: Colors.redAccent),
                              onPressed: menuNameControllers.length <= 1
                                  ? null
                                  : () {
                                setDialogState(() {
                                  menuNameControllers
                                      .removeAt(index)
                                      .dispose();
                                  menuPriceControllers
                                      .removeAt(index)
                                      .dispose();
                                });
                              },
                            ),
                          ],
                        ),
                      );
                    }),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () {
                          setDialogState(() {
                            menuNameControllers.add(TextEditingController());
                            menuPriceControllers.add(TextEditingController());
                          });
                        },
                        icon: const Icon(Icons.add_circle_outline,
                            color: Color(0xFFFF6B00)),
                        label: Text(
                          'Tambah Menu',
                          style: AppTextStyles.bodyBold
                              .copyWith(color: const Color(0xFFFF6B00)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: isSaving ? null : () => Navigator.pop(context),
                child: const Text('Batal', style: AppTextStyles.caption),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6B00),
                  foregroundColor: Colors.white,
                ),
                onPressed: isSaving
                    ? null
                    : () async {
                  final restoName = nameController.text.trim();
                  if (restoName.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Nama restoran tidak boleh kosong.'),
                        backgroundColor: Colors.orange,
                      ),
                    );
                    return;
                  }

                  final List<RestaurantMap> updatedMenus = [];
                  for (int i = 0; i < menuNameControllers.length; i++) {
                    final mName = menuNameControllers[i].text.trim();
                    final mPrice =
                        int.tryParse(menuPriceControllers[i].text.trim()) ?? 0;
                    if (mName.isNotEmpty) {
                      updatedMenus.add({
                        'name': mName,
                        'price': mPrice > 0 ? mPrice : 15000,
                      });
                    }
                  }

                  if (isEditing && updatedMenus.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Minimal isi 1 menu hidangan.'),
                        backgroundColor: Colors.orange,
                      ),
                    );
                    return;
                  }

                  setDialogState(() => isSaving = true);

                  try {
                    if (isEditing) {
                      final updatedPriceRange =
                          FirestoreService.calculatePriceRange(updatedMenus);
                      await _firestore.updateRestaurant(restaurant['id'], {
                        'name': restoName,
                        'category': selectedCategory,
                        'price': updatedPriceRange,
                        'menus': updatedMenus,
                      });

                      if (!context.mounted) return;
                      Navigator.pop(context);
                      if (!mounted) return;
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(
                          content: Text(
                              'Perubahan restoran & menu berhasil disimpan!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } else {
                      final finalMenus = updatedMenus.isNotEmpty
                          ? updatedMenus
                          : <RestaurantMap>[
                              {
                                'name': 'Menu Spesial Restoran',
                                'price': 25000,
                              },
                              {'name': 'Es Teh Manis', 'price': 5000},
                            ];
                      final priceRange =
                          FirestoreService.calculatePriceRange(finalMenus);
                      final nextNumber =
                          await _firestore.getNextRestaurantNumber();
                      final newId =
                          FirestoreService.formatRestaurantId(nextNumber);
                      final adminEmail = AuthService.buildAdminRestoEmail(
                        restoName,
                        fallbackNumber: nextNumber,
                      );
                      final adminPassword =
                          AuthService.buildAdminRestoPassword(nextNumber);

                      await AuthService().createAdminRestoAccount(
                        restaurantId: newId,
                        restaurantName: restoName,
                        email: adminEmail,
                        password: adminPassword,
                      );

                      await _firestore.addRestaurant(
                        {
                          'name': restoName,
                          'category': selectedCategory,
                          'price': priceRange,
                          'rating': '4.5',
                          'image': 'assets/images/tiptop.png',
                          'isFullBooked': false,
                          'menus': finalMenus,
                        },
                        customId: newId,
                      );

                      if (!context.mounted) return;
                      Navigator.pop(context);
                      if (!mounted) return;
                      _showCreatedAccountDialog(
                        restaurantId: newId,
                        restaurantName: restoName,
                        priceRange: priceRange,
                        email: adminEmail,
                        password: adminPassword,
                      );
                    }
                  } on FirebaseAuthException catch (e) {
                    if (context.mounted) {
                      setDialogState(() => isSaving = false);
                      final msg = e.code == 'email-already-in-use'
                          ? 'Email akun admin resto sudah digunakan di Firebase. Gunakan nama restoran yang berbeda.'
                          : AuthService.errorMessage(e);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(msg),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      setDialogState(() => isSaving = false);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Gagal menyimpan: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },
                child: isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(isEditing ? 'Simpan' : 'Tambah Restoran',
                        style: AppTextStyles.button),
              ),
            ],
          );
        },
      ),
    );
  }

  void _confirmDelete(String id, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Restoran', style: AppTextStyles.heading2),
        content: Text('Apakah kamu yakin ingin menghapus "$name"?',
            style: AppTextStyles.body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: AppTextStyles.caption),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () async {
              await _firestore.deleteRestaurant(id);
              if (!context.mounted) return;
              Navigator.pop(context);
            },
            child: const Text('Hapus', style: AppTextStyles.button),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel Kuliner',
            style: AppTextStyles.appBarTitle),
        backgroundColor: const Color(0xFFFF6B00),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar',
            onPressed: _logout,
          ),
        ],
      ),
      body: StreamBuilder<List<RestaurantMap>>(
        stream: _firestore.streamRestaurants(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final restaurantList = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF6B00), Color(0xFFFF8E3C)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Selamat Datang, Admin! 🚀',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Kelola daftar restoran dan menu kuliner dengan cepat melalui panel ini.',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Total Restoran Terdaftar: ${restaurantList.length}',
                          style: AppTextStyles.bodyBold
                              .copyWith(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Daftar Restoran & Menu',
                  style: AppTextStyles.heading2,
                ),
                const SizedBox(height: 12),
                restaurantList.isEmpty
                    ? Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Column(
                      children: [
                        Icon(Icons.restaurant_menu,
                            size: 48, color: Colors.grey.shade400),
                        const SizedBox(height: 8),
                        const Text('Belum ada data restoran',
                            style: AppTextStyles.caption),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () async {
                            await _firestore.seedRestaurants();
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content:
                                  Text('Seed 10 restoran berhasil')),
                            );
                          },
                          child: const Text('Isi Data Awal (Seed)'),
                        ),
                      ],
                    ),
                  ),
                )
                    : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: restaurantList.length,
                  itemBuilder: (context, index) {
                    final resto = restaurantList[index];
                    final menus = resto['menus'] ?? [];

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withValues(alpha: 0.1),
                            spreadRadius: 1,
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: ExpansionTile(
                        tilePadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            resto['image'] ?? 'assets/images/tiptop.png',
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            errorBuilder:
                                (context, error, stackTrace) => Container(
                              width: 50,
                              height: 50,
                              color: Colors.orange.shade100,
                              child: const Icon(Icons.restaurant,
                                  color: Color(0xFFFF6B00)),
                            ),
                          ),
                        ),
                        title: Text(
                          resto['name'] ?? '',
                          style: AppTextStyles.cardTitle,
                        ),
                        subtitle: Text(
                          '${resto['id']} • ${resto['category']} • ${resto['price'] ?? '-'} (${menus.length} Menu)',
                          style: AppTextStyles.caption,
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_rounded,
                                  color: Colors.blue, size: 20),
                              onPressed: () => _showRestaurantDialog(
                                  restaurant: resto),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_rounded,
                                  color: Colors.redAccent, size: 20),
                              onPressed: () => _confirmDelete(
                                  resto['id'], resto['name']),
                            ),
                          ],
                        ),
                        children: [
                          Container(
                            color: Colors.grey.shade50,
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Daftar Menu Hidangan:',
                                  style: AppTextStyles.bodyBold,
                                ),
                                const SizedBox(height: 6),
                                ...((menus as Iterable).map(
                                      (m) => Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 2.0),
                                    child: Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment
                                          .spaceBetween,
                                      children: [
                                        Text('• ${m['name']}',
                                            style: AppTextStyles.body),
                                        Text('Rp ${m['price']}',
                                            style: AppTextStyles
                                                .bodyBold
                                                .copyWith(
                                                color: const Color(
                                                    0xFFFF6B00))),
                                      ],
                                    ),
                                  ),
                                )),
                              ],
                            ),
                          )
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final nextNum = await _firestore.getNextRestaurantNumber();
          if (!mounted) return;
          _showRestaurantDialog(predictedNextNumber: nextNum);
        },
        backgroundColor: const Color(0xFFFF6B00),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Restoran', style: AppTextStyles.button),
      ),
    );
  }
}