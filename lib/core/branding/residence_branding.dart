class ResidenceBranding {
  const ResidenceBranding({
    required this.enabled,
    this.residenceId,
    this.residenceCode,
    this.displayName,
    this.displaySuffixLabel,
    this.fullName,
    this.logoColorUrl,
    this.logoColorType,
    this.updatedAt,
    this.logoColorPath,
  });

  static const ResidenceBranding none = ResidenceBranding(enabled: false);

  final bool enabled;
  final String? residenceId;
  final String? residenceCode;
  final String? displayName;
  final String? displaySuffixLabel;
  final String? fullName;
  final String? logoColorUrl;
  final String? logoColorType;
  final String? updatedAt;
  final String? logoColorPath;

  bool get isActive =>
      enabled &&
      (displayName?.trim().isNotEmpty ?? false) &&
      ((logoColorPath?.isNotEmpty ?? false) ||
          (logoColorUrl?.isNotEmpty ?? false));

  String get name => displayName?.trim() ?? '';

  String get title {
    final full = fullName?.trim() ?? '';
    return full.isNotEmpty ? full : name;
  }

  String get suffixCaps => (displaySuffixLabel ?? '').trim().toUpperCase();

  bool get logoIsSvg => (logoColorType ?? '').toLowerCase() == 'svg';

  static String? _text(dynamic value) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? null : text;
  }

  static dynamic _pick(Map map, String key) =>
      map[key] ?? map['${key[0].toLowerCase()}${key.substring(1)}'];

  factory ResidenceBranding.fromMap(Map map) {
    final enabled = _pick(map, 'Enabled');
    return ResidenceBranding(
      enabled: enabled == true || enabled?.toString().toLowerCase() == 'true',
      residenceId: _text(_pick(map, 'ResidenceId')),
      residenceCode: _text(_pick(map, 'ResidenceCode')),
      displayName: _text(_pick(map, 'DisplayName')),
      displaySuffixLabel: _text(_pick(map, 'DisplaySuffixLabel')),
      fullName: _text(_pick(map, 'FullName')),
      logoColorUrl: _text(_pick(map, 'LogoColorUrl')),
      logoColorType: _text(_pick(map, 'LogoColorType')),
      updatedAt: _text(_pick(map, 'UpdatedAt')),
      logoColorPath: _text(map['logoColorPath']),
    );
  }

  Map<String, dynamic> toMap() => {
        'Enabled': enabled,
        'ResidenceId': residenceId,
        'ResidenceCode': residenceCode,
        'DisplayName': displayName,
        'DisplaySuffixLabel': displaySuffixLabel,
        'FullName': fullName,
        'LogoColorUrl': logoColorUrl,
        'LogoColorType': logoColorType,
        'UpdatedAt': updatedAt,
        'logoColorPath': logoColorPath,
      };

  ResidenceBranding withLogoPath(String? path) => ResidenceBranding(
        enabled: enabled,
        residenceId: residenceId,
        residenceCode: residenceCode,
        displayName: displayName,
        displaySuffixLabel: displaySuffixLabel,
        fullName: fullName,
        logoColorUrl: logoColorUrl,
        logoColorType: logoColorType,
        updatedAt: updatedAt,
        logoColorPath: path,
      );
}
