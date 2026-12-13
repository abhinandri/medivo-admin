
import 'package:admin_web/providers/doctor_approval_provider.dart';
import 'package:admin_web/views/screens/doctor_details_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PendingDoctorsView extends StatelessWidget {
  const PendingDoctorsView({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DoctorApprovalProvider>();

    return Container(
      color: const Color(0xFF121212),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pending Doctors',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),

          if (provider.isLoading)
            const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),

          if (!provider.isLoading && provider.pendingDoctors.isEmpty)
            const Text(
              'No pending doctors',
              style: TextStyle(color: Colors.white70),
            ),

          if (!provider.isLoading && provider.pendingDoctors.isNotEmpty)
            Expanded(
              child: ListView.builder(
                itemCount: provider.pendingDoctors.length,
                itemBuilder: (context, index) {
                  final doctor = provider.pendingDoctors[index];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                DoctorDetailsPage(doctor: doctor),
                     ),
                        );
                      },
                      title: Text(
                        doctor.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        doctor.departmentName,
                        style: const TextStyle(color: Colors.white70),
                      ),
                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                        color: Colors.white38,
                        size: 16,
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
