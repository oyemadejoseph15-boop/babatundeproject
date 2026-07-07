class Doctor {
  final int userId;
  final String fullName;
  final String specialization;
  final String? bio;
  final int consultationFee; // cents
  final int yearsOfExperience;
  final String? languagesSpoken;
  final int isAvailable;

  const Doctor({
    required this.userId,
    required this.fullName,
    required this.specialization,
    this.bio,
    required this.consultationFee,
    required this.yearsOfExperience,
    this.languagesSpoken,
    required this.isAvailable,
  });

  factory Doctor.fromJson(Map<String, dynamic> json) => Doctor(
    userId: json['user_id'],
    fullName: json['full_name'],
    specialization: json['specialization'],
    bio: json['bio'],
    consultationFee: json['consultation_fee'],
    yearsOfExperience: json['years_of_experience'],
    languagesSpoken: json['languages_spoken'],
    isAvailable: json['is_available'],
  );

  String get formattedFee => '\$${(consultationFee / 100).toStringAsFixed(2)}';
}
