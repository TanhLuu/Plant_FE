import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../injection_container.dart';
import '../features/auth/data/datasources/auth_local_datasource.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/auth/presentation/bloc/auth_event.dart';
import '../features/auth/presentation/bloc/auth_state.dart';
import '../features/notification/presentation/bloc/notification_bloc.dart';
import '../features/notification/presentation/bloc/notification_event.dart';
import 'theme/app_theme.dart';
import 'router.dart';

class PlantCareApp extends StatefulWidget {
  const PlantCareApp({super.key});

  @override
  State<PlantCareApp> createState() => _PlantCareAppState();
}

class _PlantCareAppState extends State<PlantCareApp> {
  late final AuthBloc _authBloc;
  late final AppRouter _appRouter;

  @override
  void initState() {
    super.initState();
    _authBloc = getIt<AuthBloc>();
    _appRouter = AppRouter(authBloc: _authBloc);

    _authBloc.add(const CheckAuthStatusEvent());
  }

  @override
  void dispose() {
    _authBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _authBloc,
      child: BlocListener<AuthBloc, AuthState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) async {
          if (state.status == AuthStatus.authenticated) {
            final token = await getIt<AuthLocalDataSource>().getAccessToken();
            if (token != null) {
              getIt<NotificationBloc>().connectSignalR(token);
              getIt<NotificationBloc>().add(LoadNotifications());
            }
          } else if (state.status == AuthStatus.unauthenticated) {
            getIt<NotificationBloc>().disconnectSignalR();
          }
        },
        child: MaterialApp.router(
          title: 'Plant Care',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          routerConfig: _appRouter.router,
          locale: const Locale('vi', 'VN'),
          supportedLocales: const [
            Locale('vi', 'VN'),
            Locale('en', 'US'),
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
        ),
      ),
    );
  }
}
