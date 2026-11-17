import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../app/config/app_config.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';

class MapViewWidget extends StatefulWidget {
  final LatLng initialCenter;
  final double initialZoom;
  final LatLng? pickupLocation;
  final LatLng? destinationLocation;
  final LatLng? currentLocation;
  final LatLng? driverLocation;
  final List<LatLng>? nearbyDrivers;
  final List<LatLng>? routePoints;
  final ValueChanged<LatLng>? onTapLocation;
  final Future<LatLng?> Function()? onRecenter;
  final MapController? mapController;
  final bool showRecenterButton;
  final bool showZoomControls;

  const MapViewWidget({
    super.key,
    this.initialCenter = const LatLng(
      AppConstants.defaultLat,
      AppConstants.defaultLon,
    ),
    this.initialZoom = 14.0,
    this.pickupLocation,
    this.destinationLocation,
    this.currentLocation,
    this.driverLocation,
    this.nearbyDrivers,
    this.routePoints,
    this.onTapLocation,
    this.onRecenter,
    this.mapController,
    this.showRecenterButton = true,
    this.showZoomControls = false,
  });

  @override
  State<MapViewWidget> createState() => _MapViewWidgetState();
}

class _MapViewWidgetState extends State<MapViewWidget> {
  late final MapController _mapController;
  bool _isRecentering = false;

  @override
  void initState() {
    super.initState();
    _mapController = widget.mapController ?? MapController();
  }

  Future<void> _recenter() async {
    if (_isRecentering) return;

    setState(() => _isRecentering = true);
    try {
      final target = widget.onRecenter != null
          ? await widget.onRecenter!()
          : widget.currentLocation;
      if (mounted && target != null) {
        _mapController.move(target, 15.0);
      }
    } finally {
      if (mounted) {
        setState(() => _isRecentering = false);
      }
    }
  }

  void _zoomIn() {
    final zoom = _mapController.camera.zoom + 1;
    _mapController.move(_mapController.camera.center, zoom);
  }

  void _zoomOut() {
    final zoom = _mapController.camera.zoom - 1;
    _mapController.move(_mapController.camera.center, zoom);
  }

  @override
  Widget build(BuildContext context) {
    final markers = <Marker>[];

    // Current device location
    if (widget.currentLocation != null) {
      markers.add(
        Marker(
          point: widget.currentLocation!,
          width: 40,
          height: 40,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.info.withAlpha(40),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: AppColors.info,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.info.withAlpha(80),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    // Nearby drivers
    if (widget.nearbyDrivers != null) {
      for (final driverPoint in widget.nearbyDrivers!) {
        markers.add(
          Marker(
            point: driverPoint,
            width: 32,
            height: 32,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Colors.black.withAlpha(40), blurRadius: 4),
                ],
              ),
              child: const Icon(
                Icons.directions_car_rounded,
                color: AppColors.secondary,
                size: 20,
              ),
            ),
          ),
        );
      }
    }

    // Active assigned driver location
    if (widget.driverLocation != null) {
      markers.add(
        Marker(
          point: widget.driverLocation!,
          width: 40,
          height: 40,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withAlpha(100),
                  blurRadius: 8,
                ),
              ],
            ),
            child: const Icon(
              Icons.directions_car_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
        ),
      );
    }

    // Pickup location marker
    if (widget.pickupLocation != null) {
      markers.add(
        Marker(
          point: widget.pickupLocation!,
          width: 40,
          height: 40,
          alignment: Alignment.topCenter,
          child: const Icon(
            Icons.location_on_rounded,
            color: AppColors.pickupPin,
            size: 40,
          ),
        ),
      );
    }

    // Destination location marker
    if (widget.destinationLocation != null) {
      markers.add(
        Marker(
          point: widget.destinationLocation!,
          width: 40,
          height: 40,
          alignment: Alignment.topCenter,
          child: const Icon(
            Icons.location_pin,
            color: AppColors.destinationPin,
            size: 40,
          ),
        ),
      );
    }

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: widget.initialCenter,
            initialZoom: widget.initialZoom,
            onTap: (_, point) {
              if (widget.onTapLocation != null) {
                widget.onTapLocation!(point);
              }
            },
          ),
          children: [
            TileLayer(
              urlTemplate: AppConfig.effectiveTileUrl,
              userAgentPackageName: 'com.example.nex_ride_app',
            ),
            if (widget.routePoints != null && widget.routePoints!.isNotEmpty)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: widget.routePoints!,
                    strokeWidth: 5.0,
                    color: AppColors.routePolyline,
                  ),
                ],
              ),
            MarkerLayer(markers: markers),
          ],
        ),

        // Floating Map Controls
        Positioned(
          right: AppDimensions.md,
          top: AppDimensions.lg + 80,
          child: Column(
            children: [
              if (widget.showRecenterButton)
                FloatingActionButton.small(
                  heroTag: 'recenter_btn',
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.textPrimary,
                  elevation: 3,
                  onPressed: _isRecentering ? null : _recenter,
                  tooltip: 'Center on my location',
                  child: _isRecentering
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location_rounded),
                ),
              if (widget.showZoomControls) ...[
                const SizedBox(height: AppDimensions.sm),
                FloatingActionButton.small(
                  heroTag: 'zoom_in_btn',
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.textPrimary,
                  elevation: 3,
                  onPressed: _zoomIn,
                  child: const Icon(Icons.add_rounded),
                ),
                const SizedBox(height: AppDimensions.xs),
                FloatingActionButton.small(
                  heroTag: 'zoom_out_btn',
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.textPrimary,
                  elevation: 3,
                  onPressed: _zoomOut,
                  child: const Icon(Icons.remove_rounded),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
