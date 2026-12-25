import 'dart:convert';
import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:tepilog/app/theme.dart';
import 'package:tepilog/features/demo/presentation/demo_mode_provider.dart';
import 'package:tepilog/features/map/presentation/map_styles.dart';
import 'package:tepilog/features/map/presentation/providers/map_provider.dart';
import 'package:tepilog/features/map/presentation/screens/home_screen.dart';
import 'package:tepilog/shared/providers/dio_provider.dart';

class _DemoOff extends DemoModeNotifier {
  @override
  bool build() => false;
}

List<Map<String, dynamic>> _parseStyle(String raw) {
  final decoded = jsonDecode(raw) as List<dynamic>;
  return [for (final item in decoded) Map<String, dynamic>.from(item as Map)];
}

String? _lastStyler(
  List<Map<String, dynamic>> rules, {
  String? featureType,
  String? elementType,
  required String key,
}) {
  String? value;
  for (final rule in rules) {
    if (rule['featureType'] != featureType || rule['elementType'] != elementType) {
      continue;
    }
    final stylers = (rule['stylers'] as List<dynamic>?) ?? const [];
    for (final styler in stylers) {
      final map = styler as Map<String, dynamic>;
      if (map.containsKey(key)) value = map[key]?.toString();
    }
  }
  return value;
}

Color _hex(String hex) {
  final clean = hex.replaceFirst('#', '');
  return Color(int.parse('FF$clean', radix: 16));
}

double _relativeLuminance(Color c) {
  double channel(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

double _contrastRatio(Color a, Color b) {
  final l1 = _relativeLuminance(a);
  final l2 = _relativeLuminance(b);
  final hi = math.max(l1, l2);
  final lo = math.min(l1, l2);
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  for (final (name, raw) in [('light', kLightMapStyle), ('dark', kDarkMapStyle)]) {
    group('$name map style', () {
      test('parses as valid JSON rules with WCAG AA label contrast on land and roads', () {
        final rules = _parseStyle(raw);
        expect(rules, isNotEmpty);

        final ground = _hex(_lastStyler(rules, elementType: 'geometry', key: 'color')!);
        final label = _hex(_lastStyler(rules, elementType: 'labels.text.fill', key: 'color')!);
        final locality = _hex(_lastStyler(
          rules,
          featureType: 'administrative.locality',
          elementType: 'labels.text.fill',
          key: 'color',
        )!);
        final arterialFill = _hex(_lastStyler(
          rules,
          featureType: 'road.arterial',
          elementType: 'geometry.fill',
          key: 'color',
        )!);
        final arterialLabel = _hex(_lastStyler(
          rules,
          featureType: 'road.arterial',
          elementType: 'labels.text.fill',
          key: 'color',
        )!);
        final highwayFill = _hex(_lastStyler(
          rules,
          featureType: 'road.highway',
          elementType: 'geometry.fill',
          key: 'color',
        )!);
        final highwayLabel = _hex(_lastStyler(
          rules,
          featureType: 'road.highway',
          elementType: 'labels.text.fill',
          key: 'color',
        )!);

        expect(_contrastRatio(label, ground), greaterThanOrEqualTo(4.5));
        expect(_contrastRatio(locality, ground), greaterThanOrEqualTo(4.5));
        expect(_contrastRatio(arterialLabel, arterialFill), greaterThanOrEqualTo(4.5));
        expect(_contrastRatio(highwayLabel, highwayFill), greaterThanOrEqualTo(4.5));
      });

      test('keeps natural landmarks and major road names visible while hiding shop clutter', () {
        final rules = _parseStyle(raw);

        expect(_lastStyler(rules, featureType: 'poi', key: 'visibility'), 'off');
        expect(
          _lastStyler(rules, featureType: 'poi.park', elementType: 'geometry', key: 'visibility'),
          'on',
        );
        expect(
          _lastStyler(
            rules,
            featureType: 'poi.park',
            elementType: 'labels.text',
            key: 'visibility',
          ),
          'on',
        );
        expect(
          _lastStyler(
            rules,
            featureType: 'poi.attraction',
            elementType: 'labels.text',
            key: 'visibility',
          ),
          'on',
        );
        expect(
          _lastStyler(
            rules,
            featureType: 'road.highway',
            elementType: 'labels.text',
            key: 'visibility',
          ),
          'on',
        );
        expect(
          _lastStyler(
            rules,
            featureType: 'road.arterial',
            elementType: 'labels.text',
            key: 'visibility',
          ),
          'on',
        );
      });

      test('separates natural land, parks, water, and roads visibly', () {
        final rules = _parseStyle(raw);
        final ground = _hex(_lastStyler(rules, elementType: 'geometry', key: 'color')!);
        final natural = _hex(_lastStyler(
          rules,
          featureType: 'landscape.natural',
          elementType: 'geometry',
          key: 'color',
        )!);
        final terrain = _hex(_lastStyler(
          rules,
          featureType: 'landscape.natural.terrain',
          elementType: 'geometry',
          key: 'color',
        )!);
        final park = _hex(_lastStyler(
          rules,
          featureType: 'poi.park',
          elementType: 'geometry',
          key: 'color',
        )!);
        final water = _hex(
          _lastStyler(rules, featureType: 'water', elementType: 'geometry', key: 'color')!,
        );
        final arterial = _hex(_lastStyler(
          rules,
          featureType: 'road.arterial',
          elementType: 'geometry.fill',
          key: 'color',
        )!);
        final highway = _hex(_lastStyler(
          rules,
          featureType: 'road.highway',
          elementType: 'geometry.fill',
          key: 'color',
        )!);

        expect(_contrastRatio(water, ground), greaterThanOrEqualTo(1.2));
        expect(_contrastRatio(arterial, natural), greaterThanOrEqualTo(1.25));
        expect(_contrastRatio(highway, natural), greaterThanOrEqualTo(1.15));
        expect(_contrastRatio(park, terrain), greaterThanOrEqualTo(1.05));
      });
    });
  }

  group('visibleRadiusMeters and MapNotifier radius', () {
    test('covers a zoom-12 viewport and clamps to [5 km, 50 km]', () {
      const center = LatLng(-7.1867, 109.9228);
      // Approximate zoom-12 viewport (~15 km wide, ~28 km tall).
      final zoom12Bounds = LatLngBounds(
        southwest: const LatLng(-7.31, 109.85),
        northeast: const LatLng(-7.06, 109.99),
      );
      final r12 = visibleRadiusMeters(center, zoom12Bounds);
      expect(r12, greaterThan(15000));
      expect(r12, lessThan(20000));

      // Tightly zoomed-in viewport clamps up to 5 km.
      final tightBounds = LatLngBounds(
        southwest: const LatLng(-7.19, 109.92),
        northeast: const LatLng(-7.18, 109.93),
      );
      expect(visibleRadiusMeters(center, tightBounds), kMinMapRadiusMeters);

      // Country-wide viewport clamps down to the server's 50 km ceiling.
      final hugeBounds = LatLngBounds(
        southwest: const LatLng(-9.0, 107.0),
        northeast: const LatLng(-5.0, 112.0),
      );
      expect(visibleRadiusMeters(center, hugeBounds), kMaxMapRadiusMeters);

      // Uninitialized zero bounds fall back to the default zoom-12 radius.
      final emptyBounds = LatLngBounds(southwest: center, northeast: center);
      expect(visibleRadiusMeters(center, emptyBounds), kDefaultMapRadiusMeters);
    });

    test('loadNearbyLocations sends the viewport radius and reuses it on reload', () async {
      final seenRadii = <Object?>[];
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              seenRadii.add(options.queryParameters['radius']);
              handler.resolve(Response(requestOptions: options, data: const [], statusCode: 200));
            },
          ),
        );
      final container = ProviderContainer(
        overrides: [
          demoModeProvider.overrideWith(_DemoOff.new),
          dioProvider.overrideWithValue(dio),
        ],
      );
      addTearDown(container.dispose);

      // Default covers the zoom-12 opening area instead of 5 km.
      await container.read(mapProvider.notifier).loadNearbyLocations();
      expect(seenRadii.last, kDefaultMapRadiusMeters);

      // Passing a larger viewport radius updates state and is reused on retry.
      await container.read(mapProvider.notifier).loadNearbyLocations(radius: 18500);
      expect(seenRadii.last, 18500.0);

      await container.read(mapProvider.notifier).loadNearbyLocations();
      expect(seenRadii.last, 18500.0);
    });
  });

  testWidgets('HomeScreen configures GoogleMap with the wider initial zoom and map style', (
    tester,
  ) async {
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) =>
              handler.resolve(Response(requestOptions: options, data: const [], statusCode: 200)),
        ),
      );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          demoModeProvider.overrideWith(_DemoOff.new),
          dioProvider.overrideWithValue(dio),
        ],
        child: MaterialApp(theme: AppTheme.light, home: const HomeScreen()),
      ),
    );

    final map = tester.widget<GoogleMap>(find.byType(GoogleMap));
    expect(map.initialCameraPosition.zoom, kHomeMapInitialZoom);
    expect(map.initialCameraPosition.zoom, inInclusiveRange(12.0, 13.5));
    expect(map.style, kLightMapStyle);
  });
}
