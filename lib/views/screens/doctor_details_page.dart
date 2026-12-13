import 'package:admin_web/models/doctor_model.dart';
import 'package:admin_web/providers/doctor_approval_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class DoctorDetailsPage extends StatelessWidget {
  final DoctorModel doctor;

  const DoctorDetailsPage({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<DoctorApprovalProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF121212),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Doctor Details',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _profileCard(),
                  const SizedBox(width: 24),
                  _aboutCard(),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 🔥 APPROVE / REJECT ACTIONS
            if (doctor.status.toLowerCase() == 'pending')
  Row(
    mainAxisAlignment: MainAxisAlignment.end,
    children: [
      _rejectButton(context, provider),
      const SizedBox(width: 12),
      _approveButton(context, provider),
    ],
  ),
          ],
        ),
      ),
    );
  }

  // ---------------- PROFILE CARD ----------------
  Widget _profileCard() {
    return Expanded(
      child: _card(
        title: 'Profile Info',
        children: [
          _row('Name', doctor.name),
          _row('Email', doctor.email),
          _row('Phone', doctor.phone),
          _row('departmentName', doctor.departmentName),
          _row('Experience', '${doctor.experience} years'),
          _row('Status', doctor.status),

          // const SizedBox(height: 12),

//         ElevatedButton.icon(
//   onPressed: doctor.certificateUrls.isEmpty
//       ? null
//       : _openCertificate,
//   icon: const Icon(Icons.picture_as_pdf),
//   label: const Text('View Certificate'),
// ),
const SizedBox(height: 12),

if (doctor.certificateUrls.isNotEmpty) ...[
  const Text(
    'Certificates',
    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
  ),
  const SizedBox(height: 10),

  Wrap(
    spacing: 10,
    runSpacing: 10,
    children: doctor.certificateUrls.map((url) {
      final isPdf = url.toLowerCase().endsWith('.pdf');

      return ElevatedButton.icon(
        onPressed: () => _openCertificate(url),
        icon: Icon(isPdf ? Icons.picture_as_pdf : Icons.image),
        label: const Text('View'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blueGrey.shade700,
          foregroundColor: Colors.white,
        ),
      );
    }).toList(),
  ),
] else
  const Text(
    'No certificates uploaded',
    style: TextStyle(color: Colors.white54),
  ),


        ],
      ),
    );
  }

  // ---------------- ABOUT CARD ----------------
  Widget _aboutCard() {
    return Expanded(
      child: _card(
        title: 'About Doctor',
        children: [
          Text(
            doctor.about.isEmpty ? 'No description provided' : doctor.about,
            style: const TextStyle(color: Colors.white70, height: 1.6),
          ),
        ],
      ),
    );
  }

  // ---------------- ACTION BUTTONS ----------------
  Widget _approveButton(BuildContext context, DoctorApprovalProvider provider) {
    return ElevatedButton(
      onPressed: () async {
        await provider.approveDoctor(doctor.id);
        if (context.mounted) Navigator.pop(context);
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.greenAccent.shade700,
        foregroundColor: Colors.black,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: const Text(
        'Approve',
        style: TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _rejectButton(BuildContext context, DoctorApprovalProvider provider) {
    return OutlinedButton(
      onPressed: () async {
        await provider.rejectDoctor(doctor.id);
        if (context.mounted) Navigator.pop(context);
      },
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.redAccent,
        side: const BorderSide(color: Colors.redAccent),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: const Text(
        'Reject',
        style: TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }

  // ---------------- UI HELPERS ----------------
  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white54,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _card({required String title, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }

// void _openCertificate() async {
//   final uri = Uri.parse(doctor.certificateUrls as String);

//   await launchUrl(
//     uri,
//     webOnlyWindowName: '_blank', // opens in new tab
//   );
// }
void _openCertificate(String url) async {
  final uri = Uri.parse(url);

  if (!await launchUrl(
    uri,
    webOnlyWindowName: '_blank',
    mode: LaunchMode.externalApplication,
  )) {
    debugPrint('Could not open certificate');
  }
}

}
