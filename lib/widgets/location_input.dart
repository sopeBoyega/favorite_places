import 'dart:convert';

import 'package:favorite_places/models/place.dart';
import 'package:favorite_places/screens/map.dart';
import 'package:flutter/material.dart';
import 'package:location/location.dart';
import 'package:http/http.dart' as http;
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

const PUBLIC_KEY =
    "pk.eyJ1IjoibW9zb3BlMTkiLCJhIjoiY21kdWNuZGJ0MWE3azJzc2FtZ2Yzcm02MyJ9.279aegDUv6Mu0OxPP9J9zA";

class LocationInput extends StatefulWidget {
  const LocationInput({super.key, required this.onSelectLocation});

  final void Function (PlaceLocation location) onSelectLocation;

  @override
  State<LocationInput> createState() => _LocationInputState();
}

class _LocationInputState extends State<LocationInput> {
  PlaceLocation? _pickedLocation;
  var _isGettingLocation = false;

  String get locationImage {
    if (_pickedLocation == null) {
      return '';
    }
    final lat = _pickedLocation?.latitude;
    final long = _pickedLocation?.longitude;
    return "https://api.mapbox.com/styles/v1/mapbox/streets-v12/static/pin-s+f43434($long,$lat)/$long,$lat,14.18,0/600x300@2x?access_token=pk.eyJ1IjoibW9zb3BlMTkiLCJhIjoiY21kdWNuZGJ0MWE3azJzc2FtZ2Yzcm02MyJ9.279aegDUv6Mu0OxPP9J9zA";
  }

void _savePlace(double long,double lat) async {
    final url = Uri.parse(
      "https://api.mapbox.com/search/geocode/v6/reverse?longitude=$long&latitude=$lat&access_token=$PUBLIC_KEY",
    );
    final response = await http.get(url);
    final resData = json.decode(response.body);
    final address = resData["features"][0]["properties"]["full_address"];
    print(resData);

    setState(() {
      _pickedLocation = PlaceLocation(
        latitude: lat,
        longitude: long,
        address: address,
      );
      _isGettingLocation = false;
    });

    widget.onSelectLocation(_pickedLocation!);
}


  void _getCurrentLocation() async {
    Location location = Location();

    bool serviceEnabled;
    PermissionStatus permissionGranted;
    LocationData locationData;

    serviceEnabled = await location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await location.requestService();
      if (!serviceEnabled) {
        return;
      }
    }

    permissionGranted = await location.hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await location.requestPermission();
      if (permissionGranted != PermissionStatus.granted) {
        return;
      }
    }

    setState(() {
      _isGettingLocation = true;
    });

    locationData = await location.getLocation();
    final lat = locationData.latitude;
    final long = locationData.longitude;

    if (lat == null || long == null) {
      return;
    }

   _savePlace(long, lat);
  }

  void _selectOnMap() async {
   final pickedLocation = await Navigator.of(context).push<Position>(MaterialPageRoute(builder: (ctx) => MapScreen()));
 
  if (pickedLocation == null) {
    return;
  } 

  _savePlace(pickedLocation.lng.toDouble(), pickedLocation.lat.toDouble());
  }


 

  @override
  Widget build(BuildContext context) {
    Widget previewContent = Text(
      'No location chosen',
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodyLarge!.copyWith(
        color: Theme.of(context).colorScheme.onSurface,
      ),
    );

    if (_isGettingLocation) {
      previewContent = CircularProgressIndicator();
    }

    if (_pickedLocation != null) {
      previewContent = Image.network(
        locationImage,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    }
    return Column(
      children: [
        Container(
          height: 170,
          width: double.infinity,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(
              width: 1,
              color: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: 0.2),
            ),
          ),
          child: previewContent,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            TextButton.icon(
              onPressed: _getCurrentLocation,
              label: Text("Get current location"),
              icon: Icon(Icons.location_on),
            ),
            SizedBox(height: 10),
            TextButton.icon(
              onPressed: _selectOnMap,
              label: Text("Select on map"),
              icon: Icon(Icons.map),
            ),
          ],
        ),
      ],
    );
  }
}
