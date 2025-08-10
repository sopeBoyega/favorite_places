import 'package:favorite_places/models/place.dart';
import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({
    super.key,
    this.location = const PlaceLocation(
      latitude: 6.5005390646855545,
      longitude: 3.3581916923656223,
      address: "",
    ),
    this.isSelecting = true,
  });

  final PlaceLocation location;
  final bool isSelecting;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  // Use a CircleAnnotation and its manager
  MapboxMap? _mapBoxController;
  CircleAnnotationManager? _circleAnnotationManager;
  CircleAnnotation? _currentAnnotation;

  Position? _pickedLocation;

  void _addOrUpdateCircleAnnotation(Position position) {

    if (_circleAnnotationManager != null) {
      if (_currentAnnotation != null) {
        // Update the existing annotation's geometry directly
        _currentAnnotation!.geometry = Point(coordinates: position);
        // Pass the updated object to the manager
        _circleAnnotationManager!.update(_currentAnnotation!);
      } else {
        // Create a new annotation if one doesn't exist
        final circleAnnotationOptions = CircleAnnotationOptions(
          geometry: Point(coordinates: position),
          circleColor: Colors.blue.value,
          circleRadius: 10.0,
          isDraggable: true,
        );
        _circleAnnotationManager!
            .create(circleAnnotationOptions)
            .then((annotation) {
          _currentAnnotation = annotation;
        });
      }
    }
  }

  void _onMapCreated(MapboxMap controller) async {
    print("I have been summoned");
    _mapBoxController = controller;

    // Create a CircleAnnotationManager
    _circleAnnotationManager = await _mapBoxController?.annotations.createCircleAnnotationManager();

    // Set the initial circle annotation
    _addOrUpdateCircleAnnotation(
      Position(widget.location.longitude, widget.location.latitude),
    );

    _mapBoxController?.location.updateSettings(
      LocationComponentSettings(enabled: true),
    );

    _mapBoxController?.setCamera(
      CameraOptions(
        center: Point(
          coordinates:  Position(
            widget.location.longitude,
            widget.location.latitude,
          ),
        ),
        zoom: 14.0,
      ),
    );
  }

  // @override
  // void initState() {
  //   super.initState();
  //         _pickedLocation = Position(widget.location.longitude, widget.location.latitude);
 

  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isSelecting ? 'Pick your Location' : 'Your Location',
        ),
        actions: [
          if (widget.isSelecting)
            IconButton(
              onPressed: () {
                Navigator.of(context).pop(_pickedLocation);
              },
              icon: const Icon(Icons.save),
            ),
        ],
      ),
      body: MapWidget(
        onTapListener: widget.isSelecting == false ? null : (MapContentGestureContext context) {
          if (widget.isSelecting) {
            setState(() {
              _pickedLocation = context.point.coordinates;
              // Call the new function to update the circle annotation

              
              _addOrUpdateCircleAnnotation(_pickedLocation!);
            });
          }
        },
        onMapCreated: _onMapCreated,
        // The resourceOptions parameter can be removed if the token is set globally
        // resourceOptions: ResourceOptions(
        //   accessToken: 'YOUR_MAPBOX_ACCESS_TOKEN',
        // ),
      ),
    );
  }
}