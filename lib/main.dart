import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'controllers/film_controller.dart';
import 'pages/home_page.dart';

// Daftarkan controller sekali sebelum halaman dibuat.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  Get.put(FilmController());
  runApp(const MyMovieList());
}

class MyMovieList extends StatelessWidget {
  const MyMovieList({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'MyMovieList',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}
