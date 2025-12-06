import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'checkout_screen.dart';

// Model Dokter
class Doctor {
  final String name;
  final String specialty;
  final double rating;
  final int price;
  final String imageAsset; // Menggunakan URL placeholder untuk contoh

  Doctor({required this.name, required this.specialty, required this.rating, required this.price, required this.imageAsset});
}

class ProfessionalSupportScreen extends StatefulWidget {
  const ProfessionalSupportScreen({super.key});

  @override
  State<ProfessionalSupportScreen> createState() => _ProfessionalSupportScreenState();
}

class _ProfessionalSupportScreenState extends State<ProfessionalSupportScreen> {
  // Data Dummy Dokter
  final List<Doctor> doctors = [
    Doctor(name: "Dr. Sarah Lee", specialty: "Psikolog Klinis", rating: 4.8, price: 250000, imageAsset: "https://i.pravatar.cc/150?img=1"),
    Doctor(name: "Dr. Michael Chen", specialty: "Psikiater", rating: 4.9, price: 350000, imageAsset: "https://i.pravatar.cc/150?img=11"),
    Doctor(name: "Dr. Anita Wijaya", specialty: "Psikolog Anak", rating: 4.7, price: 275000, imageAsset: "https://i.pravatar.cc/150?img=5"),
    Doctor(name: "Dr. David Kumar", specialty: "Psikiater", rating: 4.9, price: 400000, imageAsset: "https://i.pravatar.cc/150?img=8"),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Column(
        children: [
          // Header Custom
          Container(
            padding: const EdgeInsets.only(top: 50, left: 24, right: 24, bottom: 24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF6240ED), Color(0xFF8065F2)]),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                    const Text("Dukungan Profesional", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  decoration: InputDecoration(
                    hintText: "Cari Dokter Profesional...",
                    fillColor: Colors.white,
                    filled: true,
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  ),
                ),
              ],
            ),
          ),
          // Grid List
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.75, // Mengatur rasio tinggi kartu
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: doctors.length,
              itemBuilder: (context, index) {
                return _buildDoctorCard(doctors[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDoctorCard(Doctor doctor) {
    final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        // PERBAIKAN: withOpacity -> withValues
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Ganti bagian Container decoration image dengan ini:
          Expanded(
            child: ClipRRect( // Tambahkan ClipRRect agar sudut gambar melengkung
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: Image.network(
                doctor.imageAsset,
                fit: BoxFit.cover,
                width: double.infinity, // Pastikan lebar penuh
                errorBuilder: (context, error, stackTrace) {
                  // Tampilkan icon orang jika gambar gagal load
                  return Container(
                    color: Colors.grey[200],
                    child: const Icon(Icons.person, size: 50, color: Colors.grey),
                  );
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                          : null,
                    ),
                  );
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(doctor.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(doctor.specialty, style: const TextStyle(color: Colors.grey, fontSize: 10)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 14),
                    Text(" ${doctor.rating}", style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(currencyFormatter.format(doctor.price), style: const TextStyle(color: Color(0xFF8065F2), fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 32,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => CheckoutScreen(doctor: doctor)),
                      );
                    },
                    style: ElevatedButton.styleFrom(padding: EdgeInsets.zero),
                    child: const Text("Konsultasi", style: TextStyle(fontSize: 12)),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}