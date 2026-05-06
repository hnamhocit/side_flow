import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';

void bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://hbjosbavkzlylyvdzrzk.supabase.co',
    anonKey: 'sb_publishable_N8-KdkcBwohbpPZDbiqm1g_iRGX73Lm',
  );

  runApp(const App());
}
