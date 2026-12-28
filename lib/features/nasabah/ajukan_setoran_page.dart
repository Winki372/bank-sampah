import 'package:flutter/material.dart';
class AjukanSetoranPage extends StatelessWidget {
final VoidCallback onBerhasil;
const AjukanSetoranPage({super.key, required this.onBerhasil});
@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(title: const Text('AjukanSetoranPage')),
body: const Center(child: Text('Belum dikerjakan: AjukanSetoranPage')),
);
}
}