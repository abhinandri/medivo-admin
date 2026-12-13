class DoctorModel {
  final String id;
  final String name;
  final String email;
  final String departmentName;
  final int experience;
  final String phone;
  final String about;
  final List<String> certificateUrls;
  final String status;

  DoctorModel({
    required this.id,
    required this.name,
    required this.email,
    required this.departmentName,
    required this.experience,
    required this.phone,
    required this.about,
    required this.certificateUrls,
    required this.status,
  });

  factory DoctorModel.fromMap(Map<String, dynamic> map, String id) {
    return DoctorModel(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      departmentName: map['departmentName'] ?? '',
      experience: (map['experience'] ?? 0) is int
          ? map['experience']
          : int.tryParse(map['experience'].toString()) ?? 0,
      phone: map['phone']?.toString() ?? '',
      about: map['about'] ?? '',
      certificateUrls:List<String>.from(map['certificateUrls'] ?? []),
      status: map['status'] ?? 'pending',
    );
  }
}
