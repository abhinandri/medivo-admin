
import 'package:admin_web/providers/doctor_approval_provider.dart';
import 'package:admin_web/views/screens/doctor_details_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DoctorManagementScreen extends StatefulWidget {
  const DoctorManagementScreen({super.key});

  @override
  State<DoctorManagementScreen> createState() =>
      _DoctorManagementScreenState();
}

class _DoctorManagementScreenState extends State<DoctorManagementScreen> {
  final TextEditingController _searchController = TextEditingController();

  String selectedStatus = 'All';

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<DoctorApprovalProvider>().fetchAllDoctors();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DoctorApprovalProvider>();

    final filteredDoctors = provider.allDoctors.where((doctor) {
      final query = _searchController.text.toLowerCase().trim();

      final matchesSearch =
          doctor.name.toLowerCase().contains(query) ||
          doctor.email.toLowerCase().contains(query);

      final matchesStatus = selectedStatus == 'All' ||
          doctor.status.toLowerCase() == selectedStatus.toLowerCase();

      return matchesSearch && matchesStatus;
    }).toList();

    return Container(
      color: const Color(0xFF121212),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Doctor Management',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'View and manage all registered doctors',
            style: TextStyle(color: Colors.white60),
          ),

          const SizedBox(height: 24),

          TextField(
            controller: _searchController,
            style: const TextStyle(color: Colors.white),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search by doctor name or email',
              hintStyle: const TextStyle(color: Colors.white54),
              prefixIcon: const Icon(Icons.search, color: Colors.white54),
              filled: true,
              fillColor: const Color(0xFF1E1E1E),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 16),

          Wrap(
            spacing: 10,
            children: ['All', 'Pending', 'Approved', 'Rejected'].map((status) {
              final isSelected = selectedStatus == status;

              return ChoiceChip(
                label: Text(status),
                selected: isSelected,
                onSelected: (_) {
                  setState(() {
                    selectedStatus = status;
                  });
                },
              );
            }).toList(),
          ),

          const SizedBox(height: 20),

          Expanded(
            child: provider.isLoadingAllDoctors
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  )
                : provider.allDoctors.isEmpty
                    ? const Center(
                        child: Text(
                          'No doctors found',
                          style: TextStyle(color: Colors.white70),
                        ),
                      )
                    : filteredDoctors.isEmpty
                        ? const Center(
                            child: Text(
                              'No matching doctors',
                              style: TextStyle(color: Colors.white70),
                            ),
                          )
                        : ListView.builder(
                            itemCount: filteredDoctors.length,
                            itemBuilder: (context, index) {
                              final doctor = filteredDoctors[index];

                              return Card(
                                color: const Color(0xFF1E1E1E),
                                margin: const EdgeInsets.only(bottom: 12),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  title: Text(
                                    doctor.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${doctor.email}\n${doctor.departmentName}',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                    ),
                                  ),
                                  isThreeLine: true,
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Chip(
                                        label: Text(doctor.status),
                                      ),
                                      const SizedBox(width: 8),
                                      const Icon(
                                        Icons.arrow_forward_ios,
                                        size: 16,
                                        color: Colors.white54,
                                      ),
                                    ],
                                  ),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            DoctorDetailsPage(doctor: doctor),
                                      ),
                                    );
                                  },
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
