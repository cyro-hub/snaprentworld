class Contact {
  final String phone;
  final String whatsapp;
  final String agentName;
  final String email;

  Contact({
    required this.phone,
    required this.whatsapp,
    required this.agentName,
    required this.email,
  });

  factory Contact.empty() {
    return Contact(whatsapp: '', agentName: '', phone: '', email: '');
  }

  factory Contact.fromJson(Map<String, dynamic> json) {
    return Contact(
      phone: json['phone'] as String,
      whatsapp: json['whatsapp'] as String,
      agentName: json['agentName'] as String,
      email: json['email'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'phone': phone,
      'whatsapp': whatsapp,
      'agentName': agentName,
      'email': email,
    };
  }

  Contact copyWith({
    String? phone,
    String? whatsapp,
    String? agentName,
    String? email,
  }) {
    return Contact(
      phone: phone ?? this.phone,
      whatsapp: whatsapp ?? this.whatsapp,
      agentName: agentName ?? this.agentName,
      email: email ?? this.email,
    );
  }
}
