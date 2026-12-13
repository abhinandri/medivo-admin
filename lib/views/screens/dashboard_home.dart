import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/dashboard_statistics_provider.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<DashboardStatisticsProvider>().fetchStatistics();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardStatisticsProvider>(
      builder: (context, provider, child) {
        return Container(
          color: const Color(0xFF121212),
          width: double.infinity,
          height: double.infinity,
          padding: const EdgeInsets.all(24),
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
                            'Failed to load statistics',
                            style: const TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            onPressed: provider.fetchStatistics,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Dashboard Overview',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Monitor your healthcare platform',
                          style: TextStyle(color: Colors.white60),
                        ),
                        const SizedBox(height: 30),

                        Expanded(
                          child: GridView.count(
                            crossAxisCount: 2,
                            crossAxisSpacing: 20,
                            mainAxisSpacing: 20,
                            childAspectRatio: 1.8,
                            children: [
                              _statCard(
                                'Total Patients',
                                provider.totalPatients,
                                Icons.people_alt_outlined,
                                Colors.blue,
                              ),
                              _statCard(
                                'Approved Doctors',
                                provider.totalDoctors,
                                Icons.medical_services_outlined,
                                Colors.green,
                              ),
                              _statCard(
                                'Pending Approvals',
                                provider.pendingDoctors,
                                Icons.pending_actions,
                                Colors.orange,
                              ),
                              _statCard(
                                'Total Appointments',
                                provider.totalAppointments,
                                Icons.calendar_month_outlined,
                                Colors.purple,
                              ),
                            ],
                          ),
                        ),

                        Align(
                          alignment: Alignment.bottomRight,
                          child: TextButton.icon(
                            onPressed: provider.fetchStatistics,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Refresh'),
                          ),
                        ),
                      ],
                    ),
        );
      },
    );
  }

  Widget _statCard(
    String title,
    int value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 30),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  value.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}