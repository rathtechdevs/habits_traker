import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';

// Import both providers
import 'task_provider_web.dart';
import 'task_provider_mobile.dart';

// Export only the providers (not the classes to avoid ambiguity)
export 'task_provider_web.dart' show taskProviderWeb;
export 'task_provider_mobile.dart' show taskProviderMobile;

// Export the appropriate provider based on platform
final taskProvider = kIsWeb ? taskProviderWeb : taskProviderMobile;
