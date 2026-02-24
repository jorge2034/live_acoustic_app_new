/// Modelo de datos para la configuración de la radio
class RadioConfig {
  final int id;
  final String radioName;
  final String description;
  final String? logo;
  final String streamingUrl;
  final ContactInfo contact;
  final SocialMedia socialMedia;

  RadioConfig({
    required this.id,
    required this.radioName,
    required this.description,
    this.logo,
    required this.streamingUrl,
    required this.contact,
    required this.socialMedia,
  });

  /// Crea una instancia de RadioConfig desde un JSON
  factory RadioConfig.fromJson(Map<String, dynamic> json) {
    return RadioConfig(
      id: json['id'] ?? 0,
      radioName: json['radio_name'] ?? 'Radio Studio 94',
      description: json['description'] ?? '',
      logo: json['logo'],
      streamingUrl: json['streaming_url'] ?? '',
      contact: ContactInfo.fromJson(json['contact'] ?? {}),
      socialMedia: SocialMedia.fromJson(json['social_media'] ?? {}),
    );
  }

  /// Convierte una instancia de RadioConfig a JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'radio_name': radioName,
      'description': description,
      'logo': logo,
      'streaming_url': streamingUrl,
      'contact': contact.toJson(),
      'social_media': socialMedia.toJson(),
    };
  }

  @override
  String toString() {
    return 'RadioConfig(id: $id, radioName: $radioName, streamingUrl: $streamingUrl)';
  }
}

/// Información de contacto
class ContactInfo {
  final String? phone;
  final String? email;
  final String? address;
  final String? whatsapp;
  final String? website;

  ContactInfo({
    this.phone,
    this.email,
    this.address,
    this.whatsapp,
    this.website,
  });

  factory ContactInfo.fromJson(Map<String, dynamic> json) {
    return ContactInfo(
      phone: json['phone'],
      email: json['email'],
      address: json['address'],
      whatsapp: json['whatsapp'],
      website: json['website'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'phone': phone,
      'email': email,
      'address': address,
      'whatsapp': whatsapp,
      'website': website,
    };
  }
}

/// Redes sociales
class SocialMedia {
  final String? facebook;
  final String? instagram;
  final String? twitter;
  final String? youtube;
  final String? tiktok;

  SocialMedia({
    this.facebook,
    this.instagram,
    this.twitter,
    this.youtube,
    this.tiktok,
  });

  factory SocialMedia.fromJson(Map<String, dynamic> json) {
    return SocialMedia(
      facebook: json['facebook'],
      instagram: json['instagram'],
      twitter: json['twitter'],
      youtube: json['youtube'],
      tiktok: json['tiktok'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'facebook': facebook,
      'instagram': instagram,
      'twitter': twitter,
      'youtube': youtube,
      'tiktok': tiktok,
    };
  }
}
