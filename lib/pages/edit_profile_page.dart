import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/account_state.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final String _nim;
  late final String _email;
  late final TextEditingController _nameController;
  late final TextEditingController _ageController;

  @override
  void initState() {
    super.initState();
    final user = context.read<AccountState>().currentUser!;
    _nim = user.nim;
    _email = user.email;
    _nameController = TextEditingController(text: user.name);
    _ageController = TextEditingController(text: user.age.toString());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    if (!_formKey.currentState!.validate()) return;

    context.read<AccountState>().updateProfile(
          name: _nameController.text.trim(),
          age: int.parse(_ageController.text.trim()),
        );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profil berhasil diperbarui')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profil')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                initialValue: _nim,
                enabled: false,
                decoration: const InputDecoration(labelText: 'NIM'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: _email,
                enabled: false,
                decoration: const InputDecoration(
                  labelText: 'Email (identitas login)',
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('edit_name'),
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nama Lengkap'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('edit_age'),
                controller: _ageController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Usia'),
                validator: (value) {
                  final age = int.tryParse(value?.trim() ?? '');
                  if (age == null) return 'Usia harus berupa angka';
                  if (age < 17 || age > 100) {
                    return 'Usia harus antara 17 dan 100';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  key: const Key('edit_save'),
                  onPressed: _saveProfile,
                  child: const Text('Simpan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
