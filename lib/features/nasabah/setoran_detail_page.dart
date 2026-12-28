import 'package:flutter/material.dart';
import '../../core/models.dart';
class SetoranDetailPage extends StatelessWidget {
final Setoran setoran;
const SetoranDetailPage({super.key, required this.setoran});
@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(title: const Text('SetoranDetailPage')),
body: const Center(child: Text('Belum dikerjakan')),
);
}
}