import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../data/datasources/upload_remote_ds.dart';

final uploadRemoteDsProvider = Provider<UploadRemoteDs>(
  (ref) => UploadRemoteDs(ref.watch(dioProvider)),
);
