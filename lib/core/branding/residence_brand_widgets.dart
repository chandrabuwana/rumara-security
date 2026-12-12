import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../design/colors.dart';
import 'residence_branding.dart';

class ResidenceLogo extends StatelessWidget {
  const ResidenceLogo({
    super.key,
    required this.branding,
    required this.size,
    this.radius,
  });

  final ResidenceBranding branding;
  final double size;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Logo ${branding.title}',
      image: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius ?? size * 0.22),
        child: SizedBox(width: size, height: size, child: _image()),
      ),
    );
  }

  Widget _image() {
    final path = branding.logoColorPath;
    final url = branding.logoColorUrl ?? '';
    final fallback = _fallback();
    if (path != null && path.isNotEmpty && File(path).existsSync()) {
      return branding.logoIsSvg
          ? SvgPicture.file(File(path), fit: BoxFit.contain)
          : Image.file(
              File(path),
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => fallback,
            );
    }
    if (url.startsWith('http')) {
      return branding.logoIsSvg
          ? SvgPicture.network(
              url,
              fit: BoxFit.contain,
              placeholderBuilder: (_) => fallback,
            )
          : Image.network(
              url,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => fallback,
            );
    }
    return fallback;
  }

  Widget _fallback() {
    final name = branding.name;
    return ColoredBox(
      color: const Color(0xFFEAF2FF),
      child: Center(
        child: Text(
          name.isEmpty ? '?' : name[0].toUpperCase(),
          style: TextStyle(
            color: const Color(0xFF0B3D91),
            fontSize: size * 0.42,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class PoweredByRumara extends StatelessWidget {
  const PoweredByRumara({
    super.key,
    this.logoHeight = 18,
    this.fontSize = 12.5,
    this.color,
  });

  final double logoHeight;
  final double fontSize;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'by RUMARA',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'by',
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
                color: color ?? const Color(0xFF56627A),
              ),
            ),
            const SizedBox(width: 6),
            SvgPicture.asset(
              'assets/images/logo_rumara_horizontal.svg',
              height: logoHeight,
            ),
          ],
        ),
      ),
    );
  }
}

class CoBrandTitle extends StatelessWidget {
  const CoBrandTitle({
    super.key,
    required this.branding,
    this.nameSize = 22,
    this.center = false,
  });

  final ResidenceBranding branding;
  final double nameSize;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final suffix = branding.suffixCaps;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          center ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Text(
          branding.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: center ? TextAlign.center : TextAlign.start,
          style: TextStyle(
            fontFamily: 'serif',
            fontSize: nameSize,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F1A2E),
            height: 1.1,
          ),
        ),
        if (suffix.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              suffix,
              style: TextStyle(
                fontSize: nameSize * 0.42,
                fontWeight: FontWeight.w700,
                letterSpacing: nameSize * 0.12,
                color: const Color(0xFF56627A),
              ),
            ),
          ),
      ],
    );
  }
}

class CoSecuritySplash extends StatelessWidget {
  const CoSecuritySplash({super.key, required this.branding});

  final ResidenceBranding branding;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final tint = primaryColor.withValues(alpha: 0.1);
    return Scaffold(
      backgroundColor: Colors.white,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.24),
            radius: 0.8,
            colors: [tint, tint.withValues(alpha: 0)],
            stops: const [0, 0.7],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ResidenceLogo(branding: branding, size: 112),
                const SizedBox(height: 18),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: CoBrandTitle(
                    branding: branding,
                    nameSize: 36,
                    center: true,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Aplikasi Security',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: primaryColor,
                  ),
                ),
                const SizedBox(height: 26),
                SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: bottom + 44,
              child: const Center(child: PoweredByRumara()),
            ),
          ],
        ),
      ),
    );
  }
}

class CoLoginBrandCard extends StatelessWidget {
  const CoLoginBrandCard({super.key, required this.branding});

  final ResidenceBranding branding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F0B3D91),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ResidenceLogo(branding: branding, size: 56),
              const SizedBox(width: 12),
              Flexible(child: CoBrandTitle(branding: branding, nameSize: 26)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Masuk ke akun security ${branding.name}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF56627A),
            ),
          ),
        ],
      ),
    );
  }
}
