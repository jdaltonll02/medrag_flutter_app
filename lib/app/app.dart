import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:dio/dio.dart';

import '../core/network/dio_client.dart';
import '../features/auth/data/datasources/auth_remote_datasource.dart';
import '../features/auth/data/repositories/auth_repository_impl.dart';
import '../features/auth/domain/usecases/login_usecase.dart';
import '../features/auth/domain/usecases/register_usecase.dart';
import '../features/auth/domain/usecases/logout_usecase.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/auth/data/models/user_model.dart';

import '../features/query/data/datasources/query_remote_datasource.dart';
import '../features/query/data/repositories/query_repository_impl.dart';
import '../features/query/presentation/bloc/query_bloc.dart';
import '../features/query/data/models/query_model.dart';

import '../features/history/presentation/bloc/history_bloc.dart';

import '../features/profile/data/datasources/profile_remote_datasource.dart';
import '../features/profile/data/repositories/profile_repository_impl.dart';
import '../features/profile/presentation/bloc/profile_bloc.dart';

import 'router.dart';
import 'theme.dart';

class MedRagApp extends StatefulWidget {
  const MedRagApp({super.key});

  @override
  State<MedRagApp> createState() => _MedRagAppState();
}

class _MedRagAppState extends State<MedRagApp> {
  late final FirebaseAuth firebaseAuth;
  late final DioClient dioClient;
  
  // Auth
  late final AuthRemoteDataSource authRemoteDataSource;
  late final AuthRepositoryImpl authRepository;
  
  // Query & History
  late final QueryRemoteDataSource queryRemoteDataSource;
  late final QueryRepositoryImpl queryRepository;
  
  // Profile
  late final ProfileRemoteDataSource profileRemoteDataSource;
  late final ProfileRepositoryImpl profileRepository;

  @override
  void initState() {
    super.initState();
    firebaseAuth = FirebaseAuth.instance;
    dioClient = DioClient(null);
    
    authRemoteDataSource = AuthRemoteDataSourceImpl(firebaseAuth: firebaseAuth);
    authRepository = AuthRepositoryImpl(
      remoteDataSource: authRemoteDataSource,
      secureStorage: null,
      userBox: Hive.box('user_box'),
    );
    
    queryRemoteDataSource = QueryRemoteDataSourceImpl(dio: dioClient.dio);
    queryRepository = QueryRepositoryImpl(
      remoteDataSource: queryRemoteDataSource,
      historyBox: Hive.box('history_box'),
    );
    
    profileRemoteDataSource = ProfileRemoteDataSourceImpl();
    profileRepository = ProfileRepositoryImpl(remoteDataSource: profileRemoteDataSource);
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepositoryImpl>.value(value: authRepository),
        RepositoryProvider<QueryRepositoryImpl>.value(value: queryRepository),
        RepositoryProvider<ProfileRepositoryImpl>.value(value: profileRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => AuthBloc(
              repository: authRepository,
              loginUseCase: LoginUseCase(authRepository),
              registerUseCase: RegisterUseCase(authRepository),
              logoutUseCase: LogoutUseCase(authRepository),
            ),
          ),
          BlocProvider(
            create: (context) => QueryBloc(
              repository: queryRepository,
            ),
          ),
          BlocProvider(
            create: (context) => HistoryBloc(
              repository: queryRepository,
            ),
          ),
          BlocProvider(
            create: (context) => ProfileBloc(
              repository: profileRepository,
            ),
          ),
        ],
        child: MaterialApp.router(
          title: 'MedRAG',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          routerConfig: AppRouter.router,
        ),
      ),
    );
  }
}
