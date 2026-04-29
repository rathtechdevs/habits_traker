import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';

// Conditional imports for Firebase compatibility
import 'task_provider_web.dart' if (dart.library.io) 'task_provider_mobile.dart';

// Export the appropriate provider based on platform
final taskProvider = kIsWeb ? taskProviderWeb : taskProviderMobile;
