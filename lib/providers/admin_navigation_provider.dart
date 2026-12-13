import 'package:flutter/material.dart';

enum AdminPage {
  dashboard,
  doctors,
  patients,
  appointments,
  settings
}

class AdminNavigationProvider extends ChangeNotifier {
  AdminPage _currentPage = AdminPage.dashboard;

  AdminPage get currentPage => _currentPage;

  void changePage(AdminPage page) {
    _currentPage = page;
    notifyListeners();
  }
}