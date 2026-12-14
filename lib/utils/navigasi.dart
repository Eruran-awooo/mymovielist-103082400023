import 'package:get/get.dart';

// Tutup snackbar dahulu agar Get.back menutup halaman atau dialog yang benar.
Future<void> kembali<T>({T? hasil}) async {
  if (Get.isSnackbarOpen) await Get.closeCurrentSnackbar();
  Get.back<T>(result: hasil);
}
