
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController namaController =
  TextEditingController();
  final TextEditingController nimController =
  TextEditingController();
  final TextEditingController lokasiController =
  TextEditingController();
  final TextEditingController mataKuliahController =
  TextEditingController();

  String? status;
  bool sedangMenyimpan = false;

  // Fungsi untuk mengirim data ke Firebase
  Future<void> simpanData() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      sedangMenyimpan = true;
    });

    try {
      await FirebaseFirestore.instance
          .collection('praktikum')
          .add({
        'nama': namaController.text.trim(),
        'nim': nimController.text.trim(),
        'lokasi': lokasiController.text.trim(),
        'mata_kuliah': mataKuliahController.text.trim(),
        'status': status,
        'waktu': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      // Kosongkan seluruh field setelah berhasil
      namaController.clear();
      nimController.clear();
      lokasiController.clear();
      mataKuliahController.clear();

      setState(() {
        status = null;
      });

      _formKey.currentState!.reset();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data berhasil dikirim!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengirim data: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          sedangMenyimpan = false;
        });
      }
    }
  }

  String? validasiInput(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Field wajib diisi';
    }
    return null;
  }

  @override
  void dispose() {
    namaController.dispose();
    nimController.dispose();
    lokasiController.dispose();
    mataKuliahController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Praktikum Firebase'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Form Data Praktikum',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),

              // Input Nama
              TextFormField(
                controller: namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: validasiInput,
              ),
              const SizedBox(height: 16),

              // Input NIM
              TextFormField(
                controller: nimController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'NIM',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.badge),
                ),
                validator: validasiInput,
              ),
              const SizedBox(height: 16),

              // Input Lokasi
              TextFormField(
                controller: lokasiController,
                decoration: const InputDecoration(
                  labelText: 'Lokasi',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_on),
                ),
                validator: validasiInput,
              ),
              const SizedBox(height: 16),

              // Input Mata Kuliah
              TextFormField(
                controller: mataKuliahController,
                decoration: const InputDecoration(
                  labelText: 'Mata Kuliah',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.menu_book),
                ),
                validator: validasiInput,
              ),
              const SizedBox(height: 16),

              // Pilihan Keterangan Kehadiran
              DropdownButtonFormField<String>(
                value: status,
                decoration: const InputDecoration(
                  labelText: 'Keterangan Kehadiran',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.fact_check),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Hadir',
                    child: Text('Hadir'),
                  ),
                  DropdownMenuItem(
                    value: 'Izin',
                    child: Text('Izin'),
                  ),
                  DropdownMenuItem(
                    value: 'Sakit',
                    child: Text('Sakit'),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    status = value;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Pilih keterangan kehadiran';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Tombol Simpan
              ElevatedButton(
                onPressed: sedangMenyimpan ? null : simpanData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                  ),
                ),
                child: sedangMenyimpan
                    ? const CircularProgressIndicator(
                  color: Colors.white,
                )
                    : const Text(
                  'Simpan ke Firebase',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
