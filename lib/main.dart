import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'theme/app_theme.dart';
import 'providers/classifier_provider.dart' as cp;
import 'providers/history_provider.dart';
import 'screens/history_screen.dart';
import 'screens/class_info_screen.dart';
import 'screens/evaluate_screen.dart';
import 'screens/detection_screen.dart';
import 'screens/splash_screen.dart';
import 'models/rifle_class.dart';

void main() {
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return const SizedBox.shrink();
  };
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => cp.SniperRifleModelsProvider()),
        ChangeNotifierProvider(create: (_) => HistoryProvider()),
      ],
      child: MaterialApp(
        title: 'Sniper Rifle',
        theme: AppTheme.darkTheme,
        debugShowCheckedModeBanner: false,
        debugShowMaterialGrid: false,
        showSemanticsDebugger: false,
        home: const SplashScreen(),
        routes: {
          '/home': (context) => const HomePage(),
        },
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  late TabController _tabController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    final classifierProvider = Provider.of<cp.SniperRifleModelsProvider>(context, listen: false);
    final hp = Provider.of<HistoryProvider>(context, listen: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      classifierProvider.init();
      hp.init();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.adjust, size: 24),
            SizedBox(width: 8),
            Text('Sniper Rifle Classifier'),
          ],
        ),
        elevation: 8,
        shadowColor: Color(0xFF5dd167).withOpacity(0.3),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ClassInfoScreen()),
            ),
            icon: const Icon(Icons.library_books),
            tooltip: 'Rifle Models',
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 0: Home - Display all 10 rifle classes
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(Dimens.paddingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Available Rifle Classes',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: const Color(0xFF5dd167),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap on any class to view details',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF888888),
                    ),
                  ),
                  const SizedBox(height: 16),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.75,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                    ),
                    itemCount: rifleClassDescriptions.length,
                    itemBuilder: (context, index) {
                      final entries = rifleClassDescriptions.entries.toList();
                      final rifleClass = entries[index].value;
                      
                      return GestureDetector(
                        onTap: () {
                          // Show description dialog
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                backgroundColor: const Color(0xFF1a1a1a),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: const BorderSide(
                                    color: Color(0xFF5dd167),
                                    width: 2,
                                  ),
                                ),
                                title: Row(
                                  children: [
                                    Text(
                                      rifleClass.icon,
                                      style: const TextStyle(fontSize: 28),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        rifleClass.name,
                                        style: const TextStyle(
                                          color: Color(0xFF5dd167),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                content: SingleChildScrollView(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.asset(
                                          rifleClass.imagePath,
                                          fit: BoxFit.cover,
                                          height: 150,
                                          width: double.infinity,
                                          errorBuilder: (context, error, stackTrace) {
                                            return Container(
                                              height: 150,
                                              color: const Color(0xFF0d1a0d),
                                              child: Center(
                                                child: Text(
                                                  rifleClass.icon,
                                                  style: const TextStyle(fontSize: 48),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'Description',
                                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                          color: const Color(0xFF5dd167),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        rifleClass.description,
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: const Color(0xFFcccccc),
                                          height: 1.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text(
                                      'Close',
                                      style: TextStyle(
                                        color: Color(0xFF5dd167),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                        child: Card(
                          elevation: 6,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: const BorderSide(
                              color: Color(0xFF5dd167),
                              width: 2,
                            ),
                          ),
                          color: const Color(0xFF1a1a1a),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(14),
                                      topRight: Radius.circular(14),
                                    ),
                                    color: const Color(0xFF0d1a0d),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(14),
                                      topRight: Radius.circular(14),
                                    ),
                                    child: Image.asset(
                                      rifleClass.imagePath,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        return Center(
                                          child: Text(
                                            rifleClass.icon,
                                            style: const TextStyle(fontSize: 48),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1a1a1a),
                                  borderRadius: const BorderRadius.only(
                                    bottomLeft: Radius.circular(14),
                                    bottomRight: Radius.circular(14),
                                  ),
                                  border: Border(
                                    top: BorderSide(
                                      color: const Color(0xFF5dd167).withOpacity(0.3),
                                      width: 1,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  rifleClass.name,
                                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    color: const Color(0xFF5dd167),
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          // Tab 1: Detect (Camera Detection)
          const DetectionScreen(),
          // Tab 2: History Screen
          const HistoryScreen(),
          // Tab 3: Analytics/Evaluate Screen
          const EvaluateScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF1a1a1a),
        selectedItemColor: const Color(0xFF5dd167),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.grid_on),
            label: 'Detect',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics),
            label: 'Analytics',
          ),
        ],
        onTap: (index) {
          setState(() {
            _currentIndex = index;
            _tabController.animateTo(index);
          });
        },
      ),
    );
  }
}
