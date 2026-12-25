import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:tepilog/features/map/data/location_repository.dart';
import 'package:tepilog/features/map/presentation/map_styles.dart';
import 'package:tepilog/features/map/presentation/widgets/place_row.dart';
import 'package:tepilog/features/post/presentation/widgets/place_pin.dart';
import 'package:tepilog/features/post/presentation/widgets/place_point_sheet.dart';
import 'package:tepilog/l10n/l10n.dart';
import 'package:tepilog/shared/network_message.dart';
import 'package:tepilog/shared/providers/dio_provider.dart';

/// Where a photo goes: a place that exists, or a new one with a name.
class PickedPlace {
  PickedPlace.existing(Location this.existing)
    : point = LatLng(existing.latitude, existing.longitude),
      name = existing.name ?? 'Tempat tanpa nama';

  const PickedPlace.fresh(this.point, this.name) : existing = null;

  final LatLng point;
  final String name;
  final Location? existing;
}

/// The server puts a photo into a place this near instead of making a new pin
/// (findOrCreateLocation in geo.service.js).
const _samePlaceMeters = 50.0;

/// Pick a place by name, or by moving the map under a pin. Returns a
/// [PickedPlace] through Navigator.pop.
class PlacePickerScreen extends ConsumerStatefulWidget {
  const PlacePickerScreen({
    super.key,
    required this.start,
    required this.photoUrl,
    @visibleForTesting this.map,
  });

  final LatLng start;

  /// The photo on the pin.
  final String photoUrl;

  /// Stands in for the Google map, which has no picture in a widget test.
  final Widget Function(VoidCallback onMoving, ValueChanged<LatLng> onMoved)? map;

  @override
  ConsumerState<PlacePickerScreen> createState() => _PlacePickerScreenState();
}

class _PlacePickerScreenState extends ConsumerState<PlacePickerScreen> {
  final _query = TextEditingController();
  final _queryFocus = FocusNode();
  final _pinFocus = FocusNode();
  final _name = TextEditingController();
  GoogleMapController? _map;
  Timer? _typing;
  Timer? _settling;

  late LatLng _point = widget.start;
  late LatLng _camera = widget.start;

  /// The last answers. They stay on screen while the next one is on its way.
  AsyncValue<Location?>? _found;
  AsyncValue<List<Location>>? _results;
  bool _checking = false;
  bool _finding = false;

  bool _moving = false;
  bool _searching = false;

  // Numbers of the last requests, so a slow answer cannot replace a newer one.
  int _check = 0;
  int _search = 0;

  LocationRepository get _places => LocationRepository(ref.read(dioProvider));

  @override
  void initState() {
    super.initState();
    _checkPoint();
  }

  @override
  void dispose() {
    _typing?.cancel();
    _settling?.cancel();
    _query.dispose();
    _queryFocus.dispose();
    _pinFocus.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _checkPoint() async {
    final mine = ++_check;
    setState(() => _checking = true);
    final found = await AsyncValue.guard<Location?>(
      () async => (await _places.getNearbyLocations(
        lat: _point.latitude,
        lng: _point.longitude,
        radius: _samePlaceMeters,
      )).firstOrNull,
    );
    if (!mounted || mine != _check) return;
    setState(() {
      _found = found;
      _checking = false;
    });
  }

  void _startMoving() => setState(() => _moving = true);

  void _moved(LatLng point) {
    setState(() => _moving = false);
    // The keyboard and the sheet resize the map; that is not a new point.
    const metre = 0.00001;
    if ((point.latitude - _point.latitude).abs() < metre &&
        (point.longitude - _point.longitude).abs() < metre) {
      return;
    }
    _point = point;
    // A search across the map is many short moves; only the last one counts.
    _check++;
    setState(() => _checking = true);
    _settling?.cancel();
    _settling = Timer(const Duration(milliseconds: 300), _checkPoint);
  }

  /// Moves the map, and with it the point, without a drag.
  void _goTo(LatLng point) {
    final map = _map;
    map == null ? _moved(point) : map.animateCamera(CameraUpdate.newLatLng(point));
  }

  /// One step that way. Half the distance within which photos share a place.
  void _step(TraversalDirection to) {
    const north = kPinStepMeters / 111320;
    final east = north / cos(_point.latitude * pi / 180);
    final (up, right) = switch (to) {
      TraversalDirection.up => (north, 0.0),
      TraversalDirection.down => (-north, 0.0),
      TraversalDirection.right => (0.0, east),
      TraversalDirection.left => (0.0, -east),
    };
    _goTo(LatLng(_point.latitude + up, _point.longitude + right));
  }

  // Not on focus alone: a keyboard has to get past the field to the sheet.
  void _openSearch() {
    if (!_searching) setState(() => _searching = true);
  }

  void _typed(String text) {
    _openSearch();
    _typing?.cancel();
    // An answer to the older text is of no use any more.
    _search++;
    final query = text.trim();
    setState(() {
      _finding = query.length >= 2;
      if (!_finding) _results = null;
    });
    if (_finding) _typing = Timer(const Duration(milliseconds: 300), () => _find(query));
  }

  Future<void> _find(String query) async {
    _typing?.cancel();
    if (query.length < 2) return;
    final mine = ++_search;
    setState(() => _finding = true);
    final results = await AsyncValue.guard(() => _places.searchLocations(query));
    if (!mounted || mine != _search) return;
    setState(() {
      _results = results;
      _finding = false;
    });
  }

  void _closeSearch({bool useAsName = false}) {
    _typing?.cancel();
    _search++;
    if (useAsName && _name.text.isEmpty) _name.text = _query.text.trim();
    _query.clear();
    _queryFocus.unfocus();
    setState(() {
      _searching = false;
      _finding = false;
      _results = null;
    });
    // On to the map, or the focus falls back into the search field.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _pinFocus.requestFocus();
    });
  }

  void _use() {
    final existing = _found?.value;
    Navigator.of(context).pop(
      existing == null
          ? PickedPlace.fresh(_point, _name.text.trim())
          : PickedPlace.existing(existing),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_searching,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _closeSearch();
      },
      child: Scaffold(
        body: Stack(
          children: [
            // Kept under the search results, so the map does not load twice.
            ExcludeFocus(
              excluding: _searching,
              child: ExcludeSemantics(excluding: _searching, child: _mapAndSheet(context)),
            ),
            if (_searching) Positioned.fill(child: _searchResults(context)),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: _topBar(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: BorderSide.none,
    );
    return Row(
      children: [
        Semantics(
          sortKey: const OrdinalSortKey(0),
          child: IconButton(
            tooltip: l10n.back,
            style: IconButton.styleFrom(
              backgroundColor: scheme.surfaceContainer,
              foregroundColor: scheme.onSurface,
              fixedSize: const Size.square(48),
              shadowColor: scheme.shadow.withValues(alpha: 0.3),
              elevation: _searching ? 0 : 3,
            ),
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Material(
            color: Colors.transparent,
            shadowColor: scheme.shadow.withValues(alpha: 0.3),
            elevation: _searching ? 0 : 3,
            borderRadius: BorderRadius.circular(24),
            child: Semantics(
              sortKey: const OrdinalSortKey(1),
              // The hint is its name until something is typed.
              label: _query.text.isEmpty ? null : l10n.searchPlaceHint,
              child: TextField(
                controller: _query,
                focusNode: _queryFocus,
                onTap: _openSearch,
                onChanged: _typed,
                onSubmitted: (text) => _find(text.trim()),
                // The server searches for no more than this.
                inputFormatters: [LengthLimitingTextInputFormatter(100)],
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l10n.searchPlaceHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: border,
                  enabledBorder: border,
                  focusedBorder: border.copyWith(
                    borderSide: BorderSide(color: scheme.onSurface, width: 1.5),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _mapAndSheet(BuildContext context) {
    final light = Theme.of(context).brightness == Brightness.light;
    return LayoutBuilder(
      builder: (context, box) => Column(
        children: [
          Expanded(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Runs on behind the round corners of the sheet; the padding
                // keeps the camera and the Google logo in the open part.
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  bottom: -28,
                  child:
                      widget.map?.call(_startMoving, _moved) ??
                      GoogleMap(
                        initialCameraPosition: CameraPosition(target: widget.start, zoom: 16),
                        style: light ? kLightMapStyle : kDarkMapStyle,
                        padding: const EdgeInsets.only(bottom: 28),
                        // The padding is applied after the first camera position and shifts
                        // it by half its height; this puts the start under the pin.
                        onMapCreated: (map) {
                          _map = map;
                          map.moveCamera(CameraUpdate.newLatLng(widget.start));
                        },
                        onTap: _goTo,
                        onCameraMoveStarted: _startMoving,
                        onCameraMove: (position) => _camera = position.target,
                        onCameraIdle: () => _moved(_camera),
                        myLocationButtonEnabled: false,
                        zoomControlsEnabled: false,
                        mapToolbarEnabled: false,
                        compassEnabled: false,
                        rotateGesturesEnabled: false,
                        tiltGesturesEnabled: false,
                      ),
                ),
                // Keeps its size when the keyboard leaves the map less than that.
                OverflowBox(
                  maxHeight: double.infinity,
                  child: PlacePin(photoUrl: widget.photoUrl, focus: _pinFocus, onStep: _step),
                ),
              ],
            ),
          ),
          ConstrainedBox(
            // What the keyboard leaves, in part: the sheet scrolls, the map stays.
            constraints: BoxConstraints(maxHeight: box.maxHeight * 0.66),
            child: SingleChildScrollView(
              child: PlacePointSheet(
                found: _found,
                checking: _checking,
                moving: _moving,
                name: _name,
                onRetry: _checkPoint,
                onUse: _use,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchResults(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final query = _query.text.trim();
    final results = _results;
    final failed = !_finding && (results?.hasError ?? false);
    // The search field grows with the text size.
    final field = max(48.0, MediaQuery.textScalerOf(context).scale(24) + 24);
    Widget line(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Semantics(liveRegion: true, child: Text(text, style: theme.textTheme.bodySmall)),
    );

    return ColoredBox(
      color: scheme.surface,
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.only(top: 8 + field + 14, bottom: 24),
          children: [
            // Always takes its room, so the list does not jump.
            SizedBox(
              height: 2,
              child: _finding && results?.value != null
                  ? LinearProgressIndicator(
                      color: scheme.onSurface,
                      backgroundColor: scheme.surfaceContainerHigh,
                      semanticsLabel: l10n.searchingSemantics,
                    )
                  : null,
            ),
            if (query.length < 2)
              line(l10n.searchMinChars)
            else if (_finding && results?.value == null)
              line(l10n.searchingEllipsis)
            else if (failed) ...[
              line(l10n.searchFailed(networkMessage(results!.error, l10n))),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: TextButton(onPressed: () => _find(query), child: Text(l10n.retry)),
                ),
              ),
            ] else if (!_finding && results!.requireValue.isEmpty)
              line(l10n.noPlaceNamed(query)),
            for (final place in results?.value ?? const <Location>[])
              PlaceRow(
                location: place,
                line: photosLine(place, l10n),
                action: l10n.chooseAction,
                onOpen: () => Navigator.of(context).pop(PickedPlace.existing(place)),
              ),
            if (query.length < 2)
              _MarkOnMap(title: l10n.dontKnowName, onTap: _closeSearch)
            else if (!_finding)
              _MarkOnMap(title: l10n.notInList, onTap: () => _closeSearch(useAsName: true)),
          ],
        ),
      ),
    );
  }
}

class _MarkOnMap extends StatelessWidget {
  const _MarkOnMap({required this.title, required this.onTap});

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
            child: Row(
              children: [
                Container(
                  width: 66,
                  height: 66,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(Icons.add_location_alt_outlined),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.titleMedium),
                      Text(l10n.markSpotOnMap, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
