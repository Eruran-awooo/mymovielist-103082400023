import 'package:flutter/material.dart';
import 'package:get/get.dart';

// Profil sederhana; nilai bertahan selama aplikasi masih berjalan.
class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  final formKey = GlobalKey<FormState>();
  final nama = TextEditingController();
  final nim = TextEditingController();
  final kelas = TextEditingController();
  final email = TextEditingController();
  final profil = ''.obs;

  @override
  void dispose() {
    for (final c in [nama, nim, kelas, email]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget input(TextEditingController c, String label, IconData icon,
          {TextInputType? keyboard}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
            controller: c,
            keyboardType: keyboard,
            autovalidateMode: AutovalidateMode.onUserInteractionIfError,
            validator: (value) {
              final teks = (value ?? '').trim();
              if (teks.isEmpty) return '$label wajib diisi';
              if (c == nim && !GetUtils.isNumericOnly(teks)) {
                return 'NIM hanya boleh berisi angka';
              }
              if (c == email && !GetUtils.isEmail(teks)) {
                return 'Format email tidak valid';
              }
              return null;
            },
            decoration: InputDecoration(
                labelText: label,
                prefixIcon: Icon(icon),
                border: const OutlineInputBorder())),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Form(
            key: formKey,
            child: Column(children: [
              input(nama, 'Nama Lengkap', Icons.person),
              input(nim, 'NIM', Icons.badge, keyboard: TextInputType.number),
              input(kelas, 'Kelas', Icons.school),
              input(email, 'Email', Icons.email,
                  keyboard: TextInputType.emailAddress),
              SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                      onPressed: () {
                        if (!formKey.currentState!.validate()) return;
                        profil.value =
                            '${nama.text.trim()}\n${nim.text.trim()} | ${kelas.text.trim()}\n${email.text.trim()}';
                        Get.snackbar(
                            'Profil', 'Biodata disimpan selama sesi ini.',
                            backgroundColor: Colors.teal.shade100);
                      },
                      child: const Text('Simpan'))),
              Obx(() => profil.value.isEmpty
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(profil.value, textAlign: TextAlign.center))),
            ])),
      ]),
    );
  }
}
