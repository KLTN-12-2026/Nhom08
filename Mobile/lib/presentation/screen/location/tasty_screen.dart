import 'package:flutter/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trove/presentation/screen/location/pick_location/map_box/home_page.dart';
import 'package:trove/presentation/bloc/map/map_bloc.dart';
import 'package:trove/services/mapbox_service.dart';
import 'package:trove/presentation/bloc/bloc_factory.dart';

class TastyScreen extends StatelessWidget {
  const TastyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => blocFactory.createMapBloc(),
      child: Center(
        child: MapBoxHomePage(),
      ),
    );
  }
}
