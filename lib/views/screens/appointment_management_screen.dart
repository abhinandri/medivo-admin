
import 'package:admin_web/providers/appointment_management_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AppointmentManagementScreen extends StatefulWidget {
  const AppointmentManagementScreen({super.key});

  @override
  State<AppointmentManagementScreen> createState() =>
      _AppointmentManagementScreenState();
}

class _AppointmentManagementScreenState
    extends State<AppointmentManagementScreen> {
  final TextEditingController _searchController = TextEditingController();

  String selectedStatus = 'All';
  String selectedPayment = 'All';

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<AppointmentManagementProvider>().fetchAppointments();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppointmentManagementProvider>();

    final searchedAppointments =
        provider.searchAppointments(_searchController.text);

    final filteredAppointments = searchedAppointments.where((appointment) {
      final status =
          (appointment['status'] ?? '').toString().toLowerCase();

      final payment =
          (appointment['paymentStatus'] ?? '').toString().toLowerCase();

      final matchesStatus = selectedStatus == 'All' ||
          status == selectedStatus.toLowerCase();

      final matchesPayment = selectedPayment == 'All' ||
          payment == selectedPayment.toLowerCase();

      return matchesStatus && matchesPayment;
    }).toList();

    return Container(
      color: const Color(0xFF121212),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Appointment Management',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'View and manage all patient appointments',
            style: TextStyle(color: Colors.white60),
          ),

          const SizedBox(height: 24),

          TextField(
            controller: _searchController,
            style: const TextStyle(color: Colors.white),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search doctor, specialization or booking ID',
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
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _buildFilter(
                label: 'Status',
                value: selectedStatus,
                options: [
                  'All',
                  'Pending',
                  'Accepted',
                  'Completed',
                  'Cancelled',
                ],
                onChanged: (value) {
                  setState(() => selectedStatus = value!);
                },
              ),
              _buildFilter(
                label: 'Payment',
                value: selectedPayment,
                options: ['All', 'Paid', 'Unpaid'],
                onChanged: (value) {
                  setState(() => selectedPayment = value!);
                },
              ),
            ],
          ),

          const SizedBox(height: 20),

          Expanded(
            child: provider.isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  )
                : provider.error != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Failed to load appointments',
                              style: const TextStyle(color: Colors.white70),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: provider.fetchAppointments,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : filteredAppointments.isEmpty
                        ? const Center(
                            child: Text(
                              'No matching appointments found',
                              style: TextStyle(color: Colors.white70),
                            ),
                          )
                        : ListView.builder(
                            itemCount: filteredAppointments.length,
                            itemBuilder: (context, index) {
                              final appointment =
                                  filteredAppointments[index];

                              return Card(
                                color: const Color(0xFF1E1E1E),
                                margin: const EdgeInsets.only(bottom: 12),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.all(16),
                                  title: Text(
                                    appointment['doctorName'] ?? 'Unknown Doctor',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(
                                      '${appointment['specialization'] ?? 'N/A'}\n'
                                      'Date: ${appointment['date'] ?? 'N/A'}\n'
                                      'Time: ${appointment['time'] ?? 'N/A'}\n'
                                      'Fee: ₹${appointment['consultationFee'] ?? 0}',
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        height: 1.6,
                                      ),
                                    ),
                                  ),
                                  isThreeLine: true,
                                  trailing: const Icon(
                                    Icons.arrow_forward_ios,
                                    size: 16,
                                    color: Colors.white54,
                                  ),
                                  onTap: () {
                                    _showAppointmentDetails(
                                      context,
                                      appointment,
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

  Widget _buildFilter({
    required String label,
    required String value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label: ',
          style: const TextStyle(color: Colors.white70),
        ),
        DropdownButton<String>(
          value: value,
          dropdownColor: const Color(0xFF2A2A2A),
          style: const TextStyle(color: Colors.white),
          underline: const SizedBox(),
          items: options.map((option) {
            return DropdownMenuItem(
              value: option,
              child: Text(option),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  void _showAppointmentDetails(
    BuildContext context,
    Map<String, dynamic> appointment,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          title: const Text(
            'Appointment Details',
            style: TextStyle(color: Colors.white),
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _detail('Booking ID', appointment['bookingId']),
                _detail('Patient Name', appointment['patientName']),
                _detail('Patient Email', appointment['patientEmail']),
                _detail('Patient ID', appointment['userId']),
                _detail('Doctor', appointment['doctorName']),
                _detail('Doctor ID', appointment['doctorId']),
                _detail('Specialization', appointment['specialization']),
                _detail('Date', appointment['date']),
                _detail('Time', appointment['time']),
                _detail('Consultation Fee',
                    '₹${appointment['consultationFee'] ?? 0}'),
                _detail('Appointment Status', appointment['status']),
                _detail('Payment Status', appointment['paymentStatus']),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _detail(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(
        '$label: ${value ?? 'N/A'}',
        style: const TextStyle(color: Colors.white70),
      ),
    );
  }
}
