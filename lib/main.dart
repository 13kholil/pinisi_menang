import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'providers.dart';
import 'admin_provider.dart';
import 'theme.dart';
import 'src/database_factory.dart';
import 'screens/dashboard_screen.dart';
import 'screens/volunteer_screen.dart';
import 'screens/voter_map_screen.dart';
import 'screens/vote_count_screen.dart';
import 'screens/more_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  initDatabaseFactory();
  await initializeDateFormatting('id_ID', null);
  runApp(const CallunkVoteApp());
}

class CallunkVoteApp extends StatelessWidget {
  const CallunkVoteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => VolunteerProvider()),
        ChangeNotifierProvider(create: (_) => AreaTargetProvider()),
        ChangeNotifierProvider(create: (_) => TaskProvider()),
        ChangeNotifierProvider(create: (_) => TpsProvider()),
        ChangeNotifierProvider(create: (_) => VoteCountProvider()),
        ChangeNotifierProvider(create: (_) => MaterialProvider()),
        ChangeNotifierProvider(create: (_) => ReportProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
      ],
      child: MaterialApp(
        title: 'Callunk Vote',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const RootNav(),
      ),
    );
  }
}

class RootNav extends StatefulWidget {
  const RootNav({super.key});
  @override
  State<RootNav> createState() => _RootNavState();
}

class _RootNavState extends State<RootNav> {
  int _index = 0;
  bool _loaded = false;

  final _pages = const [
    DashboardScreen(),
    VolunteerScreen(),
    VoterMapScreen(),
    VoteCountScreen(),
    MoreScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  String? _loadError;

  Future<void> _loadAll() async {
    try {
      await Future.wait([
        context.read<VolunteerProvider>().load(),
        context.read<AreaTargetProvider>().load(),
        context.read<TaskProvider>().load(),
        context.read<TpsProvider>().load(),
        context.read<VoteCountProvider>().load(),
        context.read<MaterialProvider>().load(),
        context.read<ReportProvider>().load(),
        context.read<AdminProvider>().load(),
      ]);
    } catch (e) {
      _loadError = e.toString();
    }
    if (mounted) setState(() => _loaded = true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_loadError != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 48),
                const SizedBox(height: 16),
                const Text('Gagal memuat data', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(_loadError!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    setState(() { _loaded = false; _loadError = null; });
                    _loadAll();
                  },
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Tutup Aplikasi?'),
            content: const Text('Anda yakin ingin keluar dari Callunk Vote?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
              ElevatedButton(
                onPressed: () { Navigator.pop(ctx); SystemNavigator.pop(); },
                child: const Text('Ya, Keluar'),
              ),
            ],
          ),
        );
      },
      child: Scaffold(
        body: IndexedStack(index: _index, children: _pages),
        bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.space_dashboard_rounded), label: 'Dasbor'),
          BottomNavigationBarItem(icon: Icon(Icons.groups_rounded), label: 'Tim'),
          BottomNavigationBarItem(icon: Icon(Icons.map_rounded), label: 'Wilayah'),
          BottomNavigationBarItem(icon: Icon(Icons.fact_check_rounded), label: 'Suara'),
          BottomNavigationBarItem(icon: Icon(Icons.more_horiz_rounded), label: 'Lainnya'),
        ],
      ),
    ));
  }
}
