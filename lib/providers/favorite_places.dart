import 'dart:io';

import 'package:favorite_places/models/place.dart';
import 'package:path_provider/path_provider.dart' as syspaths;
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart ' as sql;
import 'package:sqflite/sqlite_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FavoritePlacesProvider extends StateNotifier<List<Place>> {
  FavoritePlacesProvider() : super([]);

  Future<void>   loadPlaces() async {
    sql.Database db = await loadDB();
    final data = await db.query('user_places');
   final places =  data.map((row) {
      return Place(
        id: row['id'] as String,
        title: row['title'] as String,
        image: File(row['image'] as String),
        location: PlaceLocation(
          latitude: row['lat'] as double,
          longitude: row['lng'] as double,
          address: row['address'] as String,
        ),
      );
    }).toList();

    state = places;
  }

  // So some things happened in this function I want to note down
  // Images were ssave locally on the system to the app's directory so they could persist
  // The following packages were used sqflite,path,path_provider to facilitate the whole process
  void addFavPlace(String title, File image, PlaceLocation location) async {
    final appDir = await syspaths.getApplicationDocumentsDirectory();
    final filename = path.basename(image.path);
    final copiedImage = await image.copy("${appDir.path}/$filename");

    final newPlace = Place(
      title: title,
      image: copiedImage,
      location: location,
    );

    // Get the db path
    sql.Database db = await loadDB();

    db.insert("user_places", {
      'id': newPlace.id,
      'title': newPlace.title,
      'image': newPlace.image.path,
      'lat': newPlace.location.latitude,
      'lng': newPlace.location.longitude,
      'address': newPlace.location.address,
    });

    state = [...state, newPlace];
  }

  Future<Database> loadDB() async {
    // Get the db path
    final dbPath = await sql.getDatabasesPath();
    // Intialize the local database an create a schema
    final db = await sql.openDatabase(
      path.join(dbPath, 'places.db'),
      onCreate: (db, version) {
        return db.execute(
          'CREATE TABLE user_places(id TEXT PRIMARY KEY, title TEXT, image TEXT, lat REAL, long REAL, address TEXT)',
        );
      },
      version: 2,
    );
    return db;
  }
}

final favoritePlacesProvider =
    StateNotifierProvider<FavoritePlacesProvider, List<Place>>((ref) {
      return FavoritePlacesProvider();
    });
