import 'package:flutter/material.dart';

/// A route observer shared by the app.
///
/// Screens that keep animating while another route covers them (the adventure
/// map is the one that matters) subscribe to this and pause their idle
/// animation when they are no longer the visible route.
final RouteObserver<PageRoute<dynamic>> qTalesRouteObserver =
    RouteObserver<PageRoute<dynamic>>();
