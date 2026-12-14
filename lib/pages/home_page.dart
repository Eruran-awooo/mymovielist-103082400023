import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'beranda_page.dart';
import 'film_list_page.dart';
import 'profil_page.dart';

// IndexedStack mempertahankan isi tab saat pengguna berpindah.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final tab = 0.obs;
  final pages = const [BerandaPage(), FilmListPage(), ProfilPage()];

  @override
  Widget build(BuildContext context) {
    return Obx(() => Scaffold(
          body: IndexedStack(index: tab.value, children: pages),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: tab.value,
            onTap: (index) => tab.value = index,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.movie), label: 'Daftar Film'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.person), label: 'Profil'),
            ],
          ),
        ));
  }
}
