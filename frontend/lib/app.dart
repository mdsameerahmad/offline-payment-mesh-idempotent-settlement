
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'data/repositories/upi_repository.dart';
import 'features/home/bloc/home_bloc.dart';
import 'features/home/view/home_screen.dart';
import 'features/mesh/bloc/mesh_bloc.dart';
import 'features/mesh/view/mesh_debug_screen.dart';
import 'features/payments/bloc/payment_bloc.dart';
import 'features/payments/view/confirm_screen.dart';
import 'features/payments/view/processing_screen.dart';
import 'features/payments/view/send_screen.dart';
import 'features/payments/view/success_screen.dart';
import 'features/profile/view/profile_screen.dart';
import 'features/transactions/bloc/transactions_bloc.dart';
import 'features/transactions/view/history_screen.dart';
import 'features/transactions/view/transaction_details_screen.dart';

class UpiMeshApp extends StatelessWidget {
  const UpiMeshApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (_) => UpiRepository(),
      child: Builder(
        builder: (context) => MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) => MeshBloc(
                repository: context.read<UpiRepository>(),
              )..add(LoadMeshState()),
            ),
            BlocProvider(
              create: (_) => HomeBloc(
                repository: context.read<UpiRepository>(),
              )..add(RefreshHome()),
            ),
            BlocProvider(
              create: (_) => TransactionsBloc(
                repository: context.read<UpiRepository>(),
              )..add(TransactionsLoad()),
            ),
            BlocProvider(
              create: (context) => PaymentBloc(
                repository: context.read<UpiRepository>(),
                homeBloc: context.read<HomeBloc>(),
                transactionsBloc: context.read<TransactionsBloc>(),
              ),
            ),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.system,
            routes: {
              '/': (_) => const AppShell(),
              '/home': (_) => const HomeScreen(),
              '/send': (_) => const SendScreen(),
              '/confirm': (_) => const ConfirmScreen(),
              '/processing': (_) => const ProcessingScreen(),
              '/success': (_) => const SuccessScreen(),
              '/history': (_) => const HistoryScreen(),
              '/details': (_) => const TransactionDetailsScreen(),
              '/mesh-debug': (_) => const MeshDebugScreen(),
              '/profile': (_) => const ProfileScreen(),
            },
            initialRoute: '/',
          ),
        ),
      ),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> tabs = [
      const HomeScreen(),
      const SendScreen(showAppBar: false),
      const HistoryScreen(showAppBar: false),
      const ProfileScreen(showAppBar: false),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.send_rounded), label: 'Pay'),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
