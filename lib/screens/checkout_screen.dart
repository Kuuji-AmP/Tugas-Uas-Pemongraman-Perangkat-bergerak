import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'professional_support_screen.dart'; // Import model Doctor

class CheckoutScreen extends StatelessWidget {
  final Doctor doctor;

  const CheckoutScreen({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    const int serviceFee = 15000;
    final int total = doctor.price + serviceFee;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF6240ED), Color(0xFF8065F2)]),
          ),
        ),
        title: const Text("Checkout Konsultasi", style: TextStyle(color: Colors.white, fontSize: 16)),
        leading: const BackButton(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Kartu Dokter
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.network(doctor.imageAsset, width: 80, height: 80, fit: BoxFit.cover),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(doctor.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text(doctor.specialty, style: const TextStyle(color: Colors.grey)),
                        Row(
                          children: [
                            const Icon(Icons.star, color: Colors.amber, size: 16),
                            Text(" ${doctor.rating}", style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Form Data Pasien
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Data Pasien", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 16),
                  _buildInput("Nama Depan"),
                  const SizedBox(height: 12),
                  _buildInput("Nama Belakang"),
                  const SizedBox(height: 12),
                  _buildInput("Nomor Telepon", keyboardType: TextInputType.phone),
                  const SizedBox(height: 12),
                  _buildInput("Email", keyboardType: TextInputType.emailAddress),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Ringkasan Pembayaran
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Ringkasan Pembayaran", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 16),
                  _buildSummaryRow("Biaya Konsultasi", currencyFormatter.format(doctor.price)),
                  const SizedBox(height: 8),
                  _buildSummaryRow("Biaya Layanan", currencyFormatter.format(serviceFee)),
                  const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider()),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Total", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(currencyFormatter.format(total), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF8065F2))),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                // PERBAIKAN: Menggunakan async/await dan mounted check
                onPressed: () async {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Pembayaran berhasil! Mengalihkan ke chat...")));
                  
                  // Tunggu 2 detik
                  await Future.delayed(const Duration(seconds: 2));
                  
                  // Cek apakah widget masih aktif sebelum navigasi
                  if (!context.mounted) return;

                  Navigator.pushNamedAndRemoveUntil(context, '/chat', (route) => false);
                },
                child: const Text("Checkout Pembayaran"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInput(String label, {TextInputType keyboardType = TextInputType.text}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.grey[200]!)),
          child: TextField(
            keyboardType: keyboardType,
            decoration: const InputDecoration(border: InputBorder.none),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        Text(value),
      ],
    );
  }
}