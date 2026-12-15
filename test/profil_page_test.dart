import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mymovielist/pages/profil_page.dart';

void main() {
  const halaman = GetMaterialApp(home: ProfilPage());
  final simpan = find.text('Simpan');
  Finder kolom(String label) => find.widgetWithText(TextFormField, label);

  testWidgets('Profil menolak kolom kosong dan spasi', (tester) async {
    await tester.pumpWidget(halaman);
    await tester.enterText(kolom('Nama Lengkap'), '   ');
    await tester.tap(simpan);
    await tester.pumpAndSettle();

    for (final label in ['Nama Lengkap', 'NIM', 'Kelas', 'Email']) {
      expect(find.text('$label wajib diisi'), findsOneWidget);
    }
    expect(Get.isSnackbarOpen, isFalse);
  });

  testWidgets('Profil hanya menyimpan isian yang valid', (tester) async {
    await tester.pumpWidget(halaman);
    await tester.enterText(kolom('Nama Lengkap'), ' Rani ');
    await tester.enterText(kolom('NIM'), '00123');
    await tester.enterText(kolom('Kelas'), 'SE-01');
    await tester.enterText(kolom('Email'), 'rani@example.com');
    await tester.tap(simpan);
    await tester.pumpAndSettle();

    final biodata = find.text('Rani\n00123 | SE-01\nrani@example.com');
    expect(biodata, findsOneWidget);
    expect(find.text('Biodata disimpan selama sesi ini.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.enterText(kolom('NIM'), '12a');
    await tester.enterText(kolom('Email'), 'rani@');
    await tester.tap(simpan);
    await tester.pumpAndSettle();

    expect(find.text('NIM hanya boleh berisi angka'), findsOneWidget);
    expect(find.text('Format email tidak valid'), findsOneWidget);
    expect(Get.isSnackbarOpen, isFalse);
    expect(biodata, findsOneWidget);
  });
}
