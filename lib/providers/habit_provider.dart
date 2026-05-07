import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';

// Import both providers
import 'habit_provider_web.dart';
import 'habit_provider_mobile.dart';

// Export only the providers (not the classes to avoid ambiguity)
export 'habit_provider_web.dart' show habitProviderWeb;
export 'habit_provider_mobile.dart' show habitProviderMobile;

// Export the appropriate provider based on platform
final habitProvider = kIsWeb ? habitProviderWeb : habitProviderMobile;
