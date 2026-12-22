import 'dart:convert';

class IcyMetaData {
  final String icyBr;
  final String icyGenre;
  final String icyName;
  final String icyUrl;
  final String icyAudioInfo;
  final String icyPub;
  final String icyDescription;
  final String icyTitle;
  IcyMetaData({
    required this.icyBr,
    required this.icyGenre,
    required this.icyName,
    required this.icyUrl,
    required this.icyAudioInfo,
    required this.icyPub,
    required this.icyDescription,
    required this.icyTitle,
  });

  IcyMetaData copyWith({
    String? icyBr,
    String? icyGenre,
    String? icyName,
    String? icyUrl,
    String? icyAudioInfo,
    String? icyPub,
    String? icyDescription,
    String? icyTitle,
  }) {
    return IcyMetaData(
      icyBr: icyBr ?? this.icyBr,
      icyGenre: icyGenre ?? this.icyGenre,
      icyName: icyName ?? this.icyName,
      icyUrl: icyUrl ?? this.icyUrl,
      icyAudioInfo: icyAudioInfo ?? this.icyAudioInfo,
      icyPub: icyPub ?? this.icyPub,
      icyDescription: icyDescription ?? this.icyDescription,
      icyTitle: icyTitle ?? this.icyTitle,
    );
  }

  Map<String, dynamic> toMap() {
    final result = <String, dynamic>{};

    result.addAll({'icy-br': icyBr});
    result.addAll({'icy-genre': icyGenre});
    result.addAll({'icy-name': icyName});
    result.addAll({'icy-url': icyUrl});
    result.addAll({'icy-audio-info': icyAudioInfo});
    result.addAll({'icy-pub': icyPub});
    result.addAll({'icy-description': icyDescription});
    result.addAll({'icy-title': icyTitle});

    return result;
  }

  factory IcyMetaData.fromMap(Map<String, dynamic> map) {
    return IcyMetaData(
      icyBr: map['icy-br'] ?? '',
      icyGenre: map['icy-genre'] ?? '',
      icyName: map['icy-name'] ?? '',
      icyUrl: map['icy-url'] ?? '',
      icyAudioInfo: map['icy-audio-info'] ?? '',
      icyPub: map['icy-pub'] ?? '',
      icyDescription: map['icy-description'] ?? '',
      icyTitle: map['icy-title'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory IcyMetaData.fromJson(String source) =>
      IcyMetaData.fromMap(json.decode(source));

  bool isValid({Iterable<String> blockedTitles = const []}) {
    if (icyTitle.isEmpty) {
      return false;
    }
    final lowerTitle = icyTitle.toLowerCase();
    if (blockedTitles.any((b) => lowerTitle.contains(b.toLowerCase()))) {
      return false;
    }
    if (icyDescription.isEmpty) {
      return true;
    }
    final lowerDescription = icyDescription.toLowerCase();
    final sanitizedDescription = lowerDescription.replaceAll(
      RegExp(r'[^a-zA-Z0-9]'),
      '',
    );
    return !lowerTitle.contains(lowerDescription) &&
        !lowerTitle.contains(sanitizedDescription);
  }

  @override
  String toString() {
    return 'IcyMetaData(icyBr: $icyBr, icyGenre: $icyGenre, icyName: $icyName, icyUrl: $icyUrl, icyAudioInfo: $icyAudioInfo, icyPub: $icyPub, icyDescription: $icyDescription, icyTitle: $icyTitle)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is IcyMetaData &&
        other.icyBr == icyBr &&
        other.icyGenre == icyGenre &&
        other.icyName == icyName &&
        other.icyUrl == icyUrl &&
        other.icyAudioInfo == icyAudioInfo &&
        other.icyPub == icyPub &&
        other.icyDescription == icyDescription &&
        other.icyTitle == icyTitle;
  }

  @override
  int get hashCode {
    return icyBr.hashCode ^
        icyGenre.hashCode ^
        icyName.hashCode ^
        icyUrl.hashCode ^
        icyAudioInfo.hashCode ^
        icyPub.hashCode ^
        icyDescription.hashCode ^
        icyTitle.hashCode;
  }
}
