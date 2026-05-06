import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:side_flow/app/router/app_router.dart';
import 'package:side_flow/app/theme/app_theme.dart';
import 'package:side_flow/core/services/home_screen_widget_service.dart';
import 'package:side_flow/core/supabase/supabase_client.dart';
import 'package:side_flow/features/auth/data/auth_remote_data_source.dart';
import 'package:side_flow/features/auth/data/auth_repository_impl.dart';
import 'package:side_flow/features/auth/domain/usecases/sign_in_with_provider.dart';
import 'package:side_flow/features/auth/presentation/bloc/auth_cubit.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final AuthRepositoryImpl _authRepository;
  late final AuthCubit _authCubit;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authRepository = AuthRepositoryImpl(AuthRemoteDataSource(supabase));
    _authCubit = AuthCubit(
      authRepository: _authRepository,
      signInWithProvider: SignInWithProvider(_authRepository),
    )..initialize();
    _router = createRouter(_authCubit);
    unawaited(HomeScreenWidgetService.syncTodayAgenda());
  }

  @override
  void dispose() {
    _router.dispose();
    _authCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _authCubit,
      child: MaterialApp.router(
        themeMode: ThemeMode.system,
        debugShowCheckedModeBanner: false,
        title: 'Side Flow',
        routerConfig: _router,
        theme: appTheme,
      ),
    );
  }
}
