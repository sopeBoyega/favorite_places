import 'dart:io';

import 'package:favorite_places/models/place.dart';
import 'package:favorite_places/providers/favorite_places.dart';
import 'package:favorite_places/widgets/image_input.dart';
import 'package:favorite_places/widgets/location_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NewPlaceScreen extends ConsumerStatefulWidget {
  const NewPlaceScreen({super.key});

  @override
  ConsumerState<NewPlaceScreen> createState() => _NewPlaceScreenState();
}

class _NewPlaceScreenState extends ConsumerState<NewPlaceScreen> {
  final _formKey = GlobalKey<FormState>();
  var _enteredTitle = "";

  File? _selectedImage;
  PlaceLocation? _selectedLocation;

  void _savePlace() {
    print("Hi , I am button");
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      if (_selectedImage == null || _selectedLocation == null) {
         print(_selectedLocation);
         print(_selectedImage?.path);
        return;
      }

      ref
          .read(favoritePlacesProvider.notifier)
          .addFavPlace(_enteredTitle, _selectedImage!, _selectedLocation!);

      Navigator.of(context).pop();
    }
  }

  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Add New Place",
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  decoration: InputDecoration(label: Text("Name")),
                  style: TextStyle(color: Colors.white),
                  validator: (value) {
                    if (value == null ||
                        value.isEmpty ||
                        value.trim().length <= 1 ||
                        value.trim().length > 50) {
                      return 'Must be between 1 and 50 chracters ';
                    }
                    return null;
                  },
                  onSaved: (newValue) {
                    _enteredTitle = newValue!;
                  },
                ),
                SizedBox(height: 16),
                ImageInput(
                  onSelectImage: (image) {
                    _selectedImage = image;
                  },
                ),
                SizedBox(height: 16),
                LocationInput(
                  onSelectLocation: (location) => {
                    _selectedLocation = location
                  },
                ),
                SizedBox(height: 16),
                Padding(
                  padding: EdgeInsetsGeometry.all(10),
                  child: ElevatedButton.icon(
                    onPressed: _savePlace,
                    icon: const Icon(Icons.add),
                    style: ElevatedButton.styleFrom(
                      iconAlignment: IconAlignment.start,
                    ),
                    label: Text("Add Item"),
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
