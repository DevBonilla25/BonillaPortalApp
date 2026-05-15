import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/features/account/presentation/account_notifier.dart';
import 'package:bonilla_portal/core/utils/my_colors.dart';

/// Pantalla Mi cuenta (MVVM + Riverpod).
class AccountPage extends ConsumerStatefulWidget {
  const AccountPage({super.key});

  @override
  ConsumerState<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends ConsumerState<AccountPage> {
  void _showImageSourcePicker() {
    final notifier = ref.read(accountNotifierProvider.notifier);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Selecciona tu imagen'),
        actions: [
          TextButton(
            onPressed: () => notifier.pickImage(ImageSource.gallery, ctx),
            child: const Text('GALERIA'),
          ),
          TextButton(
            onPressed: () => notifier.pickImage(ImageSource.camera, ctx),
            child: const Text('CAMARA'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = ref.watch(accountNotifierProvider);
    final notifier = ref.read(accountNotifierProvider.notifier);

    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: const Text('Mi Cuenta'),
          ),
          body: vm.isLoading
              ? const Center(child: CircularProgressIndicator())
              : vm.user == null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          vm.errorMessage ?? 'No se pudo cargar el perfil',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      child: Column(
                        children: [
                          const SizedBox(height: 24),
                          GestureDetector(
                            onTap: _showImageSourcePicker,
                            child: CircleAvatar(
                              radius: 50,
                              backgroundColor: Colors.grey[200],
                              backgroundImage: vm.localAvatarFile != null
                                  ? FileImage(vm.localAvatarFile!)
                                  : const AssetImage('assets/img/avatar.png')
                                      as ImageProvider,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: TextField(
                              controller: notifier.nameController,
                              decoration: const InputDecoration(
                                labelText: 'Nombres',
                                prefixIcon: Icon(Icons.person),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: TextField(
                              controller: notifier.lastnameController,
                              decoration: const InputDecoration(
                                labelText: 'Apellidos',
                                prefixIcon: Icon(Icons.person_outline),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: TextField(
                              controller: notifier.phoneController,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: 'Teléfono',
                                prefixIcon: Icon(Icons.phone),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          _readOnlyRow(
                            Icons.email,
                            'Correo',
                            vm.user?.email ?? '',
                          ),
                          _readOnlyRow(
                            Icons.badge_outlined,
                            'Documento / usuario',
                            vm.user?.documento?.isNotEmpty == true
                                ? vm.user!.documento!
                                : (vm.user?.userName ?? ''),
                          ),
                          const SizedBox(height: 24),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 40),
                            child: SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: vm.isSaving
                                    ? null
                                    : () => notifier.save(context),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: MyColors.primarycolor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.save_outlined, color: Colors.white,),
                                    SizedBox(width: 10),
                                    Text('Guardar cambios', style: TextStyle(color: Colors.white),),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 40),
                            child: SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () {},
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: MyColors.primarycolor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.change_circle_outlined, color: Colors.white,),
                                    SizedBox(width: 10),
                                    Text('Cambiar Contraseña', style: TextStyle(color: Colors.white),),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
        ),
        if (vm.isSaving)
          Positioned.fill(
            child: Container(
              color: Colors.black26,
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
          ),
      ],
    );
  }

  Widget _readOnlyRow(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: MyColors.primarycolor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    color: MyColors.secondyColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  value.isEmpty ? '—' : value,
                  style: TextStyle(
                    fontSize: 15,
                    color: MyColors.secondyColorOpacity,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
