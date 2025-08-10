import 'package:favorite_places/models/place.dart';
import 'package:favorite_places/screens/map.dart';
import 'package:flutter/material.dart';

class PlaceDetails extends StatelessWidget {
  const PlaceDetails({super.key, required this.place});

  final Place place;

   String get locationImage {
 
    final lat = place.location.latitude;
    final long = place.location.longitude;
    return "https://api.mapbox.com/styles/v1/mapbox/streets-v12/static/pin-s+f43434($long,$lat)/$long,$lat,14.18,0/600x300@2x?access_token=pk.eyJ1IjoibW9zb3BlMTkiLCJhIjoiY21kdWNuZGJ0MWE3azJzc2FtZ2Yzcm02MyJ9.279aegDUv6Mu0OxPP9J9zA";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          place.title,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      body: Stack(
        children: [
          Image.file(
            place.image,
            fit: BoxFit.cover,
            height: double.infinity,
            width: double.infinity,
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Column(
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(MaterialPageRoute(builder: (ctx) => MapScreen(location: place.location,isSelecting: false,) 
                    ));
                  },
                  child: CircleAvatar(
                    radius: 70,
                    backgroundImage: NetworkImage(locationImage),
                  ),
                ),
                Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ) ,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                      Colors.transparent,
                      Colors.black54
                    ],
                    begin: Alignment.topCenter,
                    end: AlignmentGeometry.bottomCenter)
                  ),
                  child: Text(
                    textAlign:TextAlign.center,
                    place.location.address,
                    style: Theme.of(context).textTheme.titleLarge!.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
