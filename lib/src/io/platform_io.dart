/// File, HTTP and platform helpers that have a separate implementation for the web,
/// where `dart:io` is not available.
library;

export 'platform_io_web.dart' if (dart.library.io) 'platform_io_native.dart';
