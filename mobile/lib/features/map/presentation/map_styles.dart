// Quiet base maps: the photo pins carry the vivid colour, while natural land,
// water, roads, towns and landmarks stay distinct enough to orient the viewer.
// Commercial clutter and transit icons remain hidden.

/// Wide enough to show surrounding towns, landmarks and main roads around a place.
const kHomeMapInitialZoom = 12.0;

const kLightMapStyle = '''
[
  { "elementType": "geometry", "stylers": [{ "color": "#efeee9" }] },
  { "elementType": "labels.icon", "stylers": [{ "visibility": "off" }] },
  { "elementType": "labels.text.fill", "stylers": [{ "color": "#3d4047" }] },
  { "elementType": "labels.text.stroke", "stylers": [{ "color": "#f6f6f3" }, { "weight": 3 }] },
  { "featureType": "poi", "stylers": [{ "visibility": "off" }] },
  { "featureType": "poi.park", "elementType": "geometry", "stylers": [{ "visibility": "on" }, { "color": "#aec4a0" }] },
  { "featureType": "poi.park", "elementType": "labels.text", "stylers": [{ "visibility": "on" }] },
  { "featureType": "poi.park", "elementType": "labels.text.fill", "stylers": [{ "color": "#21381e" }] },
  { "featureType": "poi.park", "elementType": "labels.text.stroke", "stylers": [{ "color": "#f4f6f1" }] },
  { "featureType": "poi.attraction", "elementType": "labels.text", "stylers": [{ "visibility": "on" }] },
  { "featureType": "poi.attraction", "elementType": "labels.text.fill", "stylers": [{ "color": "#3c434d" }] },
  { "featureType": "poi.attraction", "elementType": "labels.text.stroke", "stylers": [{ "color": "#f6f6f3" }] },
  { "featureType": "transit", "stylers": [{ "visibility": "off" }] },
  { "featureType": "landscape.natural", "elementType": "geometry", "stylers": [{ "color": "#cad6c1" }] },
  { "featureType": "landscape.natural.terrain", "elementType": "geometry", "stylers": [{ "color": "#bccbb1" }] },
  { "featureType": "landscape.natural", "elementType": "labels.text", "stylers": [{ "visibility": "on" }] },
  { "featureType": "landscape.natural", "elementType": "labels.text.fill", "stylers": [{ "color": "#243b21" }] },
  { "featureType": "administrative", "elementType": "geometry.stroke", "stylers": [{ "color": "#b4b4ac" }] },
  { "featureType": "administrative", "elementType": "labels.text.fill", "stylers": [{ "color": "#3a3d45" }] },
  { "featureType": "administrative.locality", "elementType": "labels.text.fill", "stylers": [{ "color": "#1a1c21" }] },
  { "featureType": "administrative.neighborhood", "elementType": "labels.text.fill", "stylers": [{ "color": "#353840" }] },
  { "featureType": "road", "elementType": "labels", "stylers": [{ "visibility": "off" }] },
  { "featureType": "road.local", "elementType": "geometry.fill", "stylers": [{ "color": "#ffffff" }] },
  { "featureType": "road.local", "elementType": "geometry.stroke", "stylers": [{ "color": "#c2c4bc" }] },
  { "featureType": "road.arterial", "elementType": "geometry.fill", "stylers": [{ "color": "#ffffff" }] },
  { "featureType": "road.arterial", "elementType": "geometry.stroke", "stylers": [{ "color": "#9fa399" }] },
  { "featureType": "road.arterial", "elementType": "labels.text", "stylers": [{ "visibility": "on" }] },
  { "featureType": "road.arterial", "elementType": "labels.text.fill", "stylers": [{ "color": "#3f424a" }] },
  { "featureType": "road.highway", "elementType": "geometry.fill", "stylers": [{ "color": "#f2e5c6" }] },
  { "featureType": "road.highway", "elementType": "geometry.stroke", "stylers": [{ "color": "#a69168" }] },
  { "featureType": "road.highway", "elementType": "labels.text", "stylers": [{ "visibility": "on" }] },
  { "featureType": "road.highway", "elementType": "labels.text.fill", "stylers": [{ "color": "#453b29" }] },
  { "featureType": "water", "elementType": "geometry", "stylers": [{ "color": "#a8c9de" }] },
  { "featureType": "water", "elementType": "labels.text", "stylers": [{ "visibility": "on" }] },
  { "featureType": "water", "elementType": "labels.text.fill", "stylers": [{ "color": "#325369" }] }
]
''';

const kDarkMapStyle = '''
[
  { "elementType": "geometry", "stylers": [{ "color": "#1d1f24" }] },
  { "elementType": "labels.icon", "stylers": [{ "visibility": "off" }] },
  { "elementType": "labels.text.fill", "stylers": [{ "color": "#b8bcc4" }] },
  { "elementType": "labels.text.stroke", "stylers": [{ "color": "#0e0f12" }, { "weight": 3 }] },
  { "featureType": "poi", "stylers": [{ "visibility": "off" }] },
  { "featureType": "poi.park", "elementType": "geometry", "stylers": [{ "visibility": "on" }, { "color": "#1a291e" }] },
  { "featureType": "poi.park", "elementType": "labels.text", "stylers": [{ "visibility": "on" }] },
  { "featureType": "poi.park", "elementType": "labels.text.fill", "stylers": [{ "color": "#94ba8e" }] },
  { "featureType": "poi.park", "elementType": "labels.text.stroke", "stylers": [{ "color": "#0f1411" }] },
  { "featureType": "poi.attraction", "elementType": "labels.text", "stylers": [{ "visibility": "on" }] },
  { "featureType": "poi.attraction", "elementType": "labels.text.fill", "stylers": [{ "color": "#c0c5cf" }] },
  { "featureType": "poi.attraction", "elementType": "labels.text.stroke", "stylers": [{ "color": "#0e0f12" }] },
  { "featureType": "transit", "stylers": [{ "visibility": "off" }] },
  { "featureType": "landscape.natural", "elementType": "geometry", "stylers": [{ "color": "#141b16" }] },
  { "featureType": "landscape.natural.terrain", "elementType": "geometry", "stylers": [{ "color": "#19231c" }] },
  { "featureType": "landscape.natural", "elementType": "labels.text", "stylers": [{ "visibility": "on" }] },
  { "featureType": "landscape.natural", "elementType": "labels.text.fill", "stylers": [{ "color": "#8eb388" }] },
  { "featureType": "administrative", "elementType": "geometry.stroke", "stylers": [{ "color": "#454954" }] },
  { "featureType": "administrative", "elementType": "labels.text.fill", "stylers": [{ "color": "#c0c4cc" }] },
  { "featureType": "administrative.locality", "elementType": "labels.text.fill", "stylers": [{ "color": "#eaecf0" }] },
  { "featureType": "administrative.neighborhood", "elementType": "labels.text.fill", "stylers": [{ "color": "#c2c6ce" }] },
  { "featureType": "road", "elementType": "labels", "stylers": [{ "visibility": "off" }] },
  { "featureType": "road.local", "elementType": "geometry.fill", "stylers": [{ "color": "#3a3e47" }] },
  { "featureType": "road.local", "elementType": "geometry.stroke", "stylers": [{ "color": "#1b1d22" }] },
  { "featureType": "road.arterial", "elementType": "geometry.fill", "stylers": [{ "color": "#484c56" }] },
  { "featureType": "road.arterial", "elementType": "geometry.stroke", "stylers": [{ "color": "#23252b" }] },
  { "featureType": "road.arterial", "elementType": "labels.text", "stylers": [{ "visibility": "on" }] },
  { "featureType": "road.arterial", "elementType": "labels.text.fill", "stylers": [{ "color": "#d6dae3" }] },
  { "featureType": "road.highway", "elementType": "geometry.fill", "stylers": [{ "color": "#5c5445" }] },
  { "featureType": "road.highway", "elementType": "geometry.stroke", "stylers": [{ "color": "#2e2a22" }] },
  { "featureType": "road.highway", "elementType": "labels.text", "stylers": [{ "visibility": "on" }] },
  { "featureType": "road.highway", "elementType": "labels.text.fill", "stylers": [{ "color": "#eee5d2" }] },
  { "featureType": "water", "elementType": "geometry", "stylers": [{ "color": "#1c3648" }] },
  { "featureType": "water", "elementType": "labels.text", "stylers": [{ "visibility": "on" }] },
  { "featureType": "water", "elementType": "labels.text.fill", "stylers": [{ "color": "#8cb4cf" }] }
]
''';
