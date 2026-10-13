/// Replay execution, save envelopes, and cross-feature serialization codecs.
library;

import 'foundation.dart';
import 'round.dart';
import 'session.dart';

part 'replay_runtime.dart';
part 'save.dart';
part 'serialization.dart';

const int _serializationSchemaV1 = 1;
