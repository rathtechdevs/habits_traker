import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';

// Conditional imports for Firebase compatibility
import 'habit_provider_web.dart' if (dart.library.io) 'habit_provider_mobile.dart';

// Export the appropriate provider based on platform
final habitProvider = kIsWeb ? habitProviderWeb : habitProviderMobile;
