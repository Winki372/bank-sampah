import 'package:flutter/material.dart';

import '../../core/db.dart';
import '../../core/util.dart';
import 'auth_gate.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _ulang = TextEditingController();
  bool _sibuk = false;

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _pass.dispose();
    _ulang.dispose();
    super.dispose();
  }

  Future<void> _daftar() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _sibuk = true);
    try {
      // Role selalu 'nasabah' (dipaksa oleh trigger di database).
      final res = await db.auth.signUp(
        email: _email.text.trim(),
        password: _pass.text,
        data: {'nama': _nama.text.trim()},
      );
      if (!mounted) return;
      if (res.session == null) {
        notif(context,
            'Akun dibuat, tetapi perlu konfirmasi email. '
            'Matikan "Confirm email" di Supabase.',
            error: true);
        return;
      }
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const AuthGate()),
        (route) => false,
      );
    } catch (e) {
      if (mounted) notif(context, pesanError(e), error: true);
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Akun')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _form,
          child: Column(
            children: [
              TextFormField(
                controller: _nama,
                decoration:
                    const InputDecoration(labelText: 'Nama lengkap'),
                validator: (v) => (v ?? '').trim().length < 3
                    ? 'Nama minimal 3 huruf'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (v) {
                  final t = (v ?? '').trim();
                  if (t.isEmpty) return 'Email wajib diisi';
                  if (!t.contains('@') || !t.contains('.')) {
                    return 'Format email tidak valid';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _pass,
                obscureText: true,
                decoration: const InputDecoration(
                    labelText: 'Password (min. 6 karakter)'),
                validator: (v) => (v ?? '').length < 6
                    ? 'Password minimal 6 karakter'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _ulang,
                obscureText: true,
                decoration: const InputDecoration(
                    labelText: 'Ulangi password'),
                validator: (v) =>
                    v != _pass.text ? 'Password tidak sama' : null,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _sibuk ? null : _daftar,
                child: _sibuk
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Text('Daftar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
