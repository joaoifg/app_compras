import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PriceSourceBadge extends StatelessWidget {
  final String source;
  final String? freshness;

  const PriceSourceBadge({
    super.key,
    required this.source,
    this.freshness,
  });

  @override
  Widget build(BuildContext context) {
    final config = _getSourceConfig(source);
    final freshnessConfig = freshness != null ? _getFreshnessConfig(freshness!) : null;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: config.color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(config.icon, size: 14, color: config.color),
              const SizedBox(width: 4),
              Text(
                config.label,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: config.color,
                ),
              ),
            ],
          ),
        ),
        if (freshnessConfig != null) ...[
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: freshnessConfig.color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              freshnessConfig.label,
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: freshnessConfig.color,
              ),
            ),
          ),
        ],
      ],
    );
  }

  static _SourceConfig _getSourceConfig(String source) {
    switch (source) {
      case 'nfc_e':
        return _SourceConfig(
          color: Colors.green,
          icon: Icons.receipt_long,
          label: 'Nota fiscal',
        );
      case 'ocr':
        return _SourceConfig(
          color: Colors.blue,
          icon: Icons.document_scanner,
          label: 'Foto etiqueta',
        );
      case 'instagram':
        return _SourceConfig(
          color: Colors.purple,
          icon: Icons.camera_alt,
          label: 'Instagram',
        );
      case 'api':
        return _SourceConfig(
          color: Colors.teal,
          icon: Icons.cloud,
          label: 'API',
        );
      case 'manual':
      default:
        return _SourceConfig(
          color: Colors.grey,
          icon: Icons.person,
          label: 'Informado',
        );
    }
  }

  static _FreshnessConfig _getFreshnessConfig(String freshness) {
    switch (freshness) {
      case 'fresh':
        return _FreshnessConfig(color: Colors.green, label: 'Hoje');
      case 'recent':
        return _FreshnessConfig(color: Colors.orange, label: '3 dias');
      case 'aging':
        return _FreshnessConfig(color: Colors.deepOrange, label: '7 dias');
      case 'stale':
      default:
        return _FreshnessConfig(color: Colors.red, label: 'Desatualizado');
    }
  }
}

class _SourceConfig {
  final Color color;
  final IconData icon;
  final String label;

  const _SourceConfig({
    required this.color,
    required this.icon,
    required this.label,
  });
}

class _FreshnessConfig {
  final Color color;
  final String label;

  const _FreshnessConfig({required this.color, required this.label});
}
