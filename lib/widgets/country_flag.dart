import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

/// Pemetaan lengkap nama negara, kota, Grand Prix, dan kode ke ISO-2 lowercase
/// untuk memuat bendera tajam dari `https://flagcdn.com/w80/<iso2>.png`.
class CountryFlagResolver {
  CountryFlagResolver._();

  static const Map<String, String> _exactIso2 = {
    'au': 'au',
    'th': 'th',
    'id': 'id',
    'it': 'it',
    'es': 'es',
    'gb': 'gb',
    'uk': 'gb',
    'us': 'us',
    'jp': 'jp',
    'mc': 'mc',
    'bh': 'bh',
    'sa': 'sa',
    'cn': 'cn',
    'ca': 'ca',
    'at': 'at',
    'be': 'be',
    'hu': 'hu',
    'nl': 'nl',
    'az': 'az',
    'sg': 'sg',
    'mx': 'mx',
    'br': 'br',
    'qa': 'qa',
    'ae': 'ae',
    'ar': 'ar',
    'fr': 'fr',
    'de': 'de',
    'cz': 'cz',
    'sm': 'sm',
    'my': 'my',
    'pt': 'pt',
    'tr': 'tr',
    'fi': 'fi',
    'nz': 'nz',
    'za': 'za',
  };

  /// Urutan keyword spesifik terlebih dahulu agar tidak salah cocok
  /// (mis. San Marino sebelum Italy, Austria sebelum Australia, UK sebelum US).
  static const List<(String, String)> _keywordMap = [
    // San Marino
    ('san marino', 'sm'),
    ('misano', 'sm'),
    // Austria (sebelum Australia)
    ('austria', 'at'),
    ('spielberg', 'at'),
    ('red bull ring', 'at'),
    // Australia
    ('australia', 'au'),
    ('melbourne', 'au'),
    ('albert park', 'au'),
    ('phillip island', 'au'),
    ('victoria', 'au'),
    // Thailand
    ('thailand', 'th'),
    ('buriram', 'th'),
    ('chang', 'th'),
    // Indonesia
    ('indonesia', 'id'),
    ('mandalika', 'id'),
    ('lombok', 'id'),
    // Italy
    ('italy', 'it'),
    ('italian', 'it'),
    ('mugello', 'it'),
    ('scarperia', 'it'),
    ('monza', 'it'),
    ('imola', 'it'),
    ('emilia', 'it'),
    // Spain
    ('spain', 'es'),
    ('spanish', 'es'),
    ('catalonia', 'es'),
    ('catalunya', 'es'),
    ('barcelona', 'es'),
    ('montmel', 'es'),
    ('jerez', 'es'),
    ('aragon', 'es'),
    ('aragón', 'es'),
    ('alcañiz', 'es'),
    ('valencia', 'es'),
    ('ricardo tormo', 'es'),
    ('cheste', 'es'),
    // United Kingdom
    ('united kingdom', 'gb'),
    ('great britain', 'gb'),
    ('british', 'gb'),
    ('silverstone', 'gb'),
    ('northamptonshire', 'gb'),
    (', uk', 'gb'),
    // USA
    ('united states', 'us'),
    ('usa', 'us'),
    ('americas', 'us'),
    ('austin', 'us'),
    ('cota', 'us'),
    ('miami', 'us'),
    ('las vegas', 'us'),
    ('vegas', 'us'),
    // Japan
    ('japan', 'jp'),
    ('suzuka', 'jp'),
    ('motegi', 'jp'),
    // Monaco
    ('monaco', 'mc'),
    ('monte carlo', 'mc'),
    // Bahrain
    ('bahrain', 'bh'),
    ('sakhir', 'bh'),
    // Saudi Arabia
    ('saudi', 'sa'),
    ('jeddah', 'sa'),
    // China
    ('china', 'cn'),
    ('chinese', 'cn'),
    ('shanghai', 'cn'),
    // Canada
    ('canada', 'ca'),
    ('canadian', 'ca'),
    ('montreal', 'ca'),
    ('montréal', 'ca'),
    ('villeneuve', 'ca'),
    // Belgium
    ('belgium', 'be'),
    ('belgian', 'be'),
    ('spa-francorchamps', 'be'),
    ('stavelot', 'be'),
    // Hungary
    ('hungary', 'hu'),
    ('hungarian', 'hu'),
    ('hungaroring', 'hu'),
    ('mogyor', 'hu'),
    ('balaton', 'hu'),
    // Netherlands
    ('netherlands', 'nl'),
    ('dutch', 'nl'),
    ('zandvoort', 'nl'),
    ('assen', 'nl'),
    // Azerbaijan
    ('azerbaijan', 'az'),
    ('baku', 'az'),
    // Singapore
    ('singapore', 'sg'),
    ('marina bay', 'sg'),
    // Mexico
    ('mexico', 'mx'),
    ('hermanos', 'mx'),
    // Brazil
    ('brazil', 'br'),
    ('interlagos', 'br'),
    ('são paulo', 'br'),
    ('sao paulo', 'br'),
    ('goiânia', 'br'),
    ('goiania', 'br'),
    // Qatar
    ('qatar', 'qa'),
    ('lusail', 'qa'),
    // UAE
    ('uae', 'ae'),
    ('abu dhabi', 'ae'),
    ('yas marina', 'ae'),
    // Argentina
    ('argentin', 'ar'),
    ('termas', 'ar'),
    ('santiago del estero', 'ar'),
    // France
    ('france', 'fr'),
    ('french', 'fr'),
    ('le mans', 'fr'),
    ('bugatti', 'fr'),
    // Germany
    ('german', 'de'),
    ('sachsenring', 'de'),
    ('hohenstein', 'de'),
    // Czech Republic
    ('czech', 'cz'),
    ('brno', 'cz'),
    // Malaysia
    ('malaysia', 'my'),
    ('sepang', 'my'),
    ('selangor', 'my'),
    // Portugal
    ('portugal', 'pt'),
    ('portuguese', 'pt'),
    ('portim', 'pt'),
    ('algarve', 'pt'),
    // Turkey
    ('turkey', 'tr'),
    ('turki', 'tr'),
    ('turkish', 'tr'),
    ('alanya', 'tr'),
  ];

  /// Mengembalikan kode ISO-2 lowercase (mis. `'id'`, `'gb'`, `'it'`) atau `null`.
  static String? resolveIso2(String query) {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) return null;

    final direct = _exactIso2[trimmed];
    if (direct != null) return direct;

    // Cek akhiran koma 2 huruf seperti "Melbourne, AU" atau "Buriram, TH"
    final suffixMatch = RegExp(r',\s*([a-z]{2})$').firstMatch(trimmed);
    if (suffixMatch != null) {
      final code = suffixMatch.group(1)!;
      if (_exactIso2.containsKey(code)) return _exactIso2[code];
    }

    for (final entry in _keywordMap) {
      if (trimmed.contains(entry.$1)) {
        return entry.$2;
      }
    }
    return null;
  }
}

/// Widget bendera negara tajam berbasis gambar `flagcdn.com` (aman Android & Web,
/// tidak terpengaruh keterbatasan font emoji Windows/Chrome) dengan fallback
/// badge kode ISO-2 saat offline/error.
class CountryFlag extends StatelessWidget {
  /// Bisa berupa kode ISO-2 (`"id"`, `"au"`), nama negara (`"Indonesia"`),
  /// nama kota (`"Melbourne, AU"`), atau nama Grand Prix (`"Italian Grand Prix"`).
  final String countryOrQuery;
  final double width;
  final double height;
  final double borderRadius;

  const CountryFlag({
    super.key,
    required this.countryOrQuery,
    this.width = 26,
    this.height = 18,
    this.borderRadius = 4,
  });

  Widget _buildFallbackBadge(String label) {
    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: AppColors.border,
          width: 0.9,
        ),
      ),
      child: Text(
        label,
        maxLines: 1,
        style: AppTextStyles.telemetrySm(
          color: AppColors.textPrimary,
        ).copyWith(
          fontSize: (height * 0.5).clamp(8.0, 11.0),
          fontWeight: FontWeight.w700,
          height: 1.0,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final iso2 = CountryFlagResolver.resolveIso2(countryOrQuery);
    if (iso2 == null) {
      return _buildFallbackBadge('GP');
    }

    final url = 'https://flagcdn.com/w80/$iso2.png';
    final fallbackLabel = iso2.toUpperCase();

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.18),
          width: 0.8,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
          (borderRadius - 0.5).clamp(0.0, 12.0),
        ),
        child: Image.network(
          url,
          width: width,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _buildFallbackBadge(fallbackLabel),
        ),
      ),
    );
  }
}
