import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

const navy = Color(0xff062A63);
const blue = Color(0xff1264D8);
const green = Color(0xff35B96B);
const yellow = Color(0xffF5B82E);
const red = Color(0xffD92D20);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase initialization error: $e');
  }

  runApp(const SecureGuardApp());
}

class SecureGuardApp extends StatelessWidget {
  const SecureGuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SecureGuard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: blue),
        scaffoldBackgroundColor: const Color(0xffF5F7FA),
        useMaterial3: true,
      ),
      routes: {
        '/': (_) => const LoginScreen(),
        '/dashboard': (_) => const DashboardScreen(),
        '/shifts': (_) => const ShiftsScreen(),
        '/shifts/create': (_) => const ShiftFormScreen(),
        '/guard': (_) => const GuardScreen(),
        '/attendance': (_) => const AttendanceScreen(),
        '/sites': (_) => const SitesScreen(),
        '/alerts': (_) => const AlertsScreen(),
        '/incidents': (_) => const IncidentsScreen(),
        '/incidents/report': (_) => const IncidentFormScreen(),
        '/notifications': (_) => const NotificationsScreen(),
        '/audit': (_) => const AuditScreen(),
      },
    );
  }
}

// ============================================================
// APP DATA
// ============================================================

class AppData {
  static FirebaseFirestore? get firestore =>
      Firebase.apps.isEmpty ? null : FirebaseFirestore.instance;

  static final shifts = <Map<String, String>>[
    {
      'site': 'ABC Corporate Office',
      'guard': 'Raj Kumar',
      'time': '08:00 AM – 08:00 PM',
      'status': 'Covered',
    },
    {
      'site': 'XYZ Apartments',
      'guard': 'Suresh Kumar',
      'time': '08:00 AM – 08:00 PM',
      'status': 'Missed',
    },
    {
      'site': 'Tech Park',
      'guard': 'Arun Kumar',
      'time': '08:00 AM – 08:00 PM',
      'status': 'Pending',
    },
    {
      'site': 'Mall Security',
      'guard': 'Vikram Singh',
      'time': 'Off Duty',
      'status': 'Off Duty',
    },
  ];

  static final sites = <Map<String, String>>[
    {
      'name': 'ABC Corporate Office',
      'guards': '12 / 12 Guards',
      'detail': 'Last check-in 07:56 AM',
      'status': 'Covered',
    },
    {
      'name': 'XYZ Apartments',
      'guards': '8 / 10 Guards',
      'detail': 'Shift starts 08:00 AM',
      'status': 'Pending',
    },
    {
      'name': 'Tech Park',
      'guards': '14 / 15 Guards',
      'detail': 'Missed check-in 17 min ago',
      'status': 'At Risk',
    },
    {
      'name': 'Mall Security',
      'guards': 'No active shift',
      'detail': '',
      'status': 'Off Duty',
    },
    {
      'name': 'Factory Unit',
      'guards': '6 / 6 Guards',
      'detail': 'Last check-in 07:54 AM',
      'status': 'Covered',
    },
  ];

  static final incidents = <Map<String, String>>[
    {
      'title': 'Unauthorized Entry',
      'site': 'ABC Corporate Office',
      'reporter': 'Raj Kumar',
      'time': '10:42 PM',
      'severity': 'Critical',
      'status': 'Open',
    },
    {
      'title': 'Property Damage',
      'site': 'XYZ Apartments',
      'reporter': 'Suresh Kumar',
      'time': '08:15 PM',
      'severity': 'High',
      'status': 'Investigating',
    },
    {
      'title': 'Visitor Issue',
      'site': 'Tech Park',
      'reporter': 'Arun Kumar',
      'time': '06:30 PM',
      'severity': 'Medium',
      'status': 'Resolved',
    },
  ];

  static Future<void> addShift(
    Map<String, dynamic> data,
  ) async {
    shifts.insert(
      0,
      data.map(
        (key, value) => MapEntry(key, '$value'),
      ),
    );

    try {
      await firestore?.collection('shifts').add({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error adding shift: $e');
    }
  }

  static Future<void> addIncident(
    Map<String, dynamic> data,
  ) async {
    incidents.insert(
      0,
      data.map(
        (key, value) => MapEntry(key, '$value'),
      ),
    );

    try {
      await firestore?.collection('incidents').add({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error adding incident: $e');
    }
  }

  static Future<void> audit(
    String action,
    String detail,
  ) async {
    try {
      await firestore?.collection('auditEvents').add({
        'action': action,
        'detail': detail,
        'actor': 'Raj Kumar',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error adding audit event: $e');
    }
  }
}

// ============================================================
// APP SHELL
// ============================================================

class AppShell extends StatelessWidget {
  final String title;
  final Widget child;
  final bool back;
  final int selected;

  const AppShell({
    super.key,
    required this.title,
    required this.child,
    this.back = false,
    this.selected = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 17,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            back
                ? Icons.arrow_back_ios_new
                : Icons.menu,
          ),
          onPressed: () {
            if (back) {
              Navigator.pop(context);
            }
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.notifications_none,
            ),
            onPressed: () {
              Navigator.pushNamed(
                context,
                '/notifications',
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: child,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: (index) {
          final routes = [
            '/dashboard',
            '/sites',
            '/shifts',
            '/alerts',
            '/audit',
          ];

          Navigator.pushReplacementNamed(
            context,
            routes[index],
          );
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.location_on_outlined),
            selectedIcon: Icon(Icons.location_on),
            label: 'Sites',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Shifts',
          ),
          NavigationDestination(
            icon: Icon(Icons.warning_amber_outlined),
            selectedIcon: Icon(Icons.warning),
            label: 'Alerts',
          ),
          NavigationDestination(
            icon: Icon(Icons.more_horiz),
            label: 'More',
          ),
        ],
      ),
    );
  }
}

// ============================================================
// COMMON WIDGETS
// ============================================================

class SGCard extends StatelessWidget {
  final Widget child;

  const SGCard({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 6),
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(
          color: Color(0xffE4E7EC),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: child,
      ),
    );
  }
}

class Status extends StatelessWidget {
  final String label;

  const Status(
    this.label, {
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final lower = label.toLowerCase();

    final color = lower.contains('cover') ||
            lower.contains('checked') ||
            lower.contains('resolved')
        ? green
        : lower.contains('miss') ||
                lower.contains('risk') ||
                lower.contains('critical') ||
                lower.contains('high') ||
                lower.contains('open')
            ? red
            : lower.contains('pending') ||
                    lower.contains('medium')
                ? yellow
                : Colors.blueGrey;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;

  const PrimaryButton(
    this.text, {
    super.key,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: blue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

// ============================================================
// LOGIN
// ============================================================

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() =>
      _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController(
    text: 'admin@secureguard.com',
  );

  final password = TextEditingController();

  bool visible = false;
  bool busy = false;

  Future<void> login() async {
    if (email.text.isEmpty ||
        password.text.isEmpty) {
      toast('Enter email and password');
      return;
    }

    setState(() {
      busy = true;
    });

    try {
      if (Firebase.apps.isNotEmpty) {
        await FirebaseAuth.instance
            .signInWithEmailAndPassword(
          email: email.text.trim(),
          password: password.text,
        );
      }

      if (mounted) {
        Navigator.pushReplacementNamed(
          context,
          '/dashboard',
        );
      }
    } on FirebaseAuthException catch (e) {
      toast(
        e.message ?? 'Unable to sign in',
      );
    } catch (e) {
      toast('Login failed');
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
        });
      }
    }
  }

  void toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: navy,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            children: [
              const Spacer(),

              const Icon(
                Icons.shield_outlined,
                color: Colors.white,
                size: 58,
              ),

              const SizedBox(height: 10),

              const Text(
                'SecureGuard',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const Text(
                'Security Operations',
                style: TextStyle(
                  color: Color(0xffBDD0EF),
                ),
              ),

              const Spacer(),

              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Welcome Back!',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall!
                      .copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),

              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Please sign in to continue',
                  style: TextStyle(
                    color: Color(0xffBDD0EF),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              TextField(
                controller: email,
                keyboardType:
                    TextInputType.emailAddress,
                decoration:
                    const InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  hintText:
                      'Enter email or phone',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 12),

              TextField(
                controller: password,
                obscureText: !visible,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  hintText: 'Enter password',
                  border:
                      const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        visible = !visible;
                      });
                    },
                    icon: Icon(
                      visible
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    '☐ Remember me',
                    style: TextStyle(
                      color: Colors.white,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      toast(
                        'Password reset instructions sent.',
                      );
                    },
                    child: const Text(
                      'Forgot Password?',
                      style: TextStyle(
                        color: Color(0xffA9CCFF),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              PrimaryButton(
                busy ? 'SIGNING IN...' : 'LOGIN',
                onPressed: busy ? null : login,
              ),

              TextButton.icon(
                onPressed: () {
                  Navigator.pushReplacementNamed(
                    context,
                    '/dashboard',
                  );
                },
                icon: const Icon(
                  Icons.fingerprint,
                  color: Colors.white,
                ),
                label: const Text(
                  'Login with Biometrics',
                  style: TextStyle(
                    color: Colors.white,
                  ),
                ),
              ),

              const Spacer(),

              const Text(
                'Secure. Reliable. Always Protected.',
                style: TextStyle(
                  color: Color(0xffAEC2E2),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// DASHBOARD
// ============================================================

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Admin Dashboard',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Good Morning, Admin 👋',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),

          const Text(
            '12 Aug 2026',
            style: TextStyle(
              color: Colors.grey,
            ),
          ),

          const SizedBox(height: 16),

          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics:
                const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.75,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            children: const [
              _Stat(
                '250',
                'Total Guards',
                blue,
              ),
              _Stat(
                '232',
                'Present',
                green,
              ),
              _Stat(
                '10',
                'Late',
                yellow,
              ),
              _Stat(
                '8',
                'Missed Shifts',
                red,
              ),
            ],
          ),

          const SizedBox(height: 8),

          const Text(
            'Site Coverage',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),

          SGCard(
            child: Row(
              children: [
                Container(
                  width: 112,
                  height: 112,
                  decoration:
                      const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: SweepGradient(
                      colors: [
                        green,
                        green,
                        yellow,
                        red,
                        Colors.blueGrey,
                        green,
                      ],
                    ),
                  ),
                  child: Center(
                    child: Container(
                      width: 82,
                      height: 82,
                      decoration:
                          const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Text(
                          '73%\nCovered',
                          textAlign:
                              TextAlign.center,
                          style: TextStyle(
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 22),

                const Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      _Legend(
                        'Covered',
                        38,
                        green,
                      ),
                      _Legend(
                        'Pending',
                        4,
                        yellow,
                      ),
                      _Legend(
                        'At Risk',
                        3,
                        red,
                      ),
                      _Legend(
                        'Off Duty',
                        7,
                        Colors.blueGrey,
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Total Sites: 52',
                        style: TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Alerts',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),

          ...[
            '3 guards missed check-in',
            '2 coverage warnings',
            '1 critical incident reported',
          ].map(
            (message) => ListTile(
              tileColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(10),
              ),
              leading: const Icon(
                Icons.warning_amber_rounded,
                color: yellow,
              ),
              title: Text(message),
              trailing: const Icon(
                Icons.chevron_right,
              ),
              onTap: () {
                Navigator.pushNamed(
                  context,
                  '/alerts',
                );
              },
            ),
          ),

          const SizedBox(height: 8),

          PrimaryButton(
            'CREATE SHIFT',
            onPressed: () {
              Navigator.pushNamed(
                context,
                '/shifts/create',
              );
            },
          ),

          TextButton(
            onPressed: () {
              Navigator.pushNamed(
                context,
                '/sites',
              );
            },
            child: const Text(
              'View Coverage',
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String number;
  final String label;
  final Color color;

  const _Stat(
    this.number,
    this.label,
    this.color,
  );

  @override
  Widget build(BuildContext context) {
    return SGCard(
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        mainAxisAlignment:
            MainAxisAlignment.center,
        children: [
          Text(
            number,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final String text;
  final int number;
  final Color color;

  const _Legend(
    this.text,
    this.number,
    this.color,
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 3,
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 4,
            backgroundColor: color,
          ),
          const SizedBox(width: 7),
          Text(text),
          const Spacer(),
          Text(
            '$number',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// SHIFTS
// ============================================================

class ShiftsScreen extends StatelessWidget {
  const ShiftsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Shift Assignments',
      selected: 2,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Today     Upcoming     History',
            style: TextStyle(
              color: blue,
              fontWeight: FontWeight.bold,
            ),
          ),

          const Divider(),

          const Text(
            '12 Aug 2026',
            style: TextStyle(
              color: Colors.grey,
            ),
          ),

          ...AppData.shifts.map(
            (shift) => SGCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          shift['site']!,
                          style:
                              const TextStyle(
                            fontWeight:
                                FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '👤 ${shift['guard']}',
                        ),
                        Text(
                          '◷ ${shift['time']}',
                          style:
                              const TextStyle(
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.end,
                    children: [
                      Status(
                        shift['status']!,
                      ),
                      IconButton(
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            '/shifts/create',
                          );
                        },
                        icon: const Icon(
                          Icons.edit_outlined,
                          size: 19,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          PrimaryButton(
            '+ CREATE SHIFT',
            onPressed: () {
              Navigator.pushNamed(
                context,
                '/shifts/create',
              );
            },
          ),
        ],
      ),
    );
  }
}

// ============================================================
// CREATE SHIFT
// ============================================================

class ShiftFormScreen extends StatefulWidget {
  const ShiftFormScreen({super.key});

  @override
  State<ShiftFormScreen> createState() =>
      _ShiftFormScreenState();
}

class _ShiftFormScreenState
    extends State<ShiftFormScreen> {
  String guard = 'Raj Kumar';
  String site = 'ABC Corporate Office';

  Future<void> submit() async {
    await AppData.addShift({
      'site': site,
      'guard': guard,
      'time': '08:00 AM – 08:00 PM',
      'status': 'Pending',
    });

    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Shift assigned successfully',
          ),
        ),
      );

      Navigator.pushReplacementNamed(
        context,
        '/shifts',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Create Shift',
      back: true,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Select(
            label: 'Select Guard',
            value: guard,
            items: const [
              'Raj Kumar',
              'Suresh Kumar',
              'Arun Kumar',
            ],
            change: (value) {
              setState(() {
                guard = value;
              });
            },
          ),

          _Select(
            label: 'Select Site',
            value: site,
            items: AppData.sites
                .map((site) => site['name']!)
                .toList(),
            change: (value) {
              setState(() {
                site = value;
              });
            },
          ),

          const _Field(
            'Date',
            '12 Aug 2026',
          ),

          const Row(
            children: [
              Expanded(
                child: _Field(
                  'Start Time',
                  '08:00 AM',
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _Field(
                  'End Time',
                  '08:00 PM',
                ),
              ),
            ],
          ),

          const _Field(
            'Grace Period',
            '15 minutes',
          ),

          const SizedBox(height: 12),

          PrimaryButton(
            'ASSIGN SHIFT',
            onPressed: submit,
          ),

          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('CANCEL'),
          ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final String value;

  const _Field(
    this.label,
    this.value,
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 14,
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 6),

          TextFormField(
            initialValue: value,
            readOnly: true,
            decoration:
                const InputDecoration(
              border: OutlineInputBorder(),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _Select extends StatelessWidget {
  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String> change;

  const _Select({
    required this.label,
    required this.value,
    required this.items,
    required this.change,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 14,
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 6),

          DropdownButtonFormField<String>(
            value: value,
            items: items
                .map(
                  (item) =>
                      DropdownMenuItem<String>(
                    value: item,
                    child: Text(item),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) {
                change(value);
              }
            },
            decoration:
                const InputDecoration(
              border: OutlineInputBorder(),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// GUARD DASHBOARD
// ============================================================

class GuardScreen extends StatefulWidget {
  const GuardScreen({super.key});

  @override
  State<GuardScreen> createState() =>
      _GuardScreenState();
}

class _GuardScreenState
    extends State<GuardScreen> {
  bool checked = false;

  void check() {
    setState(() {
      checked = true;
    });

    AppData.audit(
      'Checked in',
      'ABC Corporate Office',
    );

    ScaffoldMessenger.of(context)
        .showSnackBar(
      const SnackBar(
        content: Text(
          'Check-in recorded at 07:55 AM',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Guard Dashboard',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Good Morning, Raj 👋',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),

          SGCard(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Text(
                  "TODAY'S SHIFT",
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),

                const Text(
                  'ABC Corporate Office',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight:
                        FontWeight.w700,
                  ),
                ),

                const Text(
                  '08:00 AM – 08:00 PM',
                ),

                const SizedBox(height: 10),

                Status(
                  checked
                      ? 'Checked In'
                      : 'Pending Check-in',
                ),

                const SizedBox(height: 14),

                PrimaryButton(
                  checked
                      ? 'CHECKED IN'
                      : 'CHECK IN',
                  onPressed:
                      checked ? null : check,
                ),
              ],
            ),
          ),

          const Text(
            'Upcoming',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),

          const SGCard(
            child: ListTile(
              title: Text(
                'XYZ Residential Complex',
              ),
              subtitle: Text(
                'Tomorrow · 08:00 AM – 08:00 PM',
              ),
            ),
          ),

          Row(
            children: [
              Expanded(
                child: TextButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      '/attendance',
                    );
                  },
                  icon: const Icon(
                    Icons.fact_check,
                  ),
                  label: const Text(
                    'Attendance',
                  ),
                ),
              ),
              Expanded(
                child: TextButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      '/incidents/report',
                    );
                  },
                  icon: const Icon(
                    Icons.report_problem,
                  ),
                  label: const Text(
                    'Report Incident',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================
// ATTENDANCE
// ============================================================

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() =>
      _AttendanceScreenState();
}

class _AttendanceScreenState
    extends State<AttendanceScreen> {
  bool checked = false;

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Attendance',
      back: true,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SGCard(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Text(
                  'ABC CORPORATE OFFICE',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const Text('12 Aug 2026'),

                const Divider(),

                const Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Scheduled\n08:00 AM',
                    ),
                    Text(
                      'Current Time\n07:55 AM',
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    const Text('Status  '),
                    Status(
                      checked
                          ? 'Checked In'
                          : 'Pending',
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                PrimaryButton(
                  checked
                      ? 'CHECKED IN'
                      : 'CHECK IN',
                  onPressed: checked
                      ? null
                      : () {
                          setState(() {
                            checked = true;
                          });

                          AppData.audit(
                            'Checked in',
                            'ABC Corporate Office',
                          );
                        },
                ),
              ],
            ),
          ),

          const Text(
            "Today's History",
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),

          const SGCard(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  '11 Aug 2026',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '● Checked Out — 08:02 PM',
                ),
                Text(
                  '● Checked In — 07:58 AM',
                ),
                SizedBox(height: 12),
                Text(
                  '10 Aug 2026',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '● Checked Out — 08:01 PM',
                ),
                Text(
                  '● Checked In — 07:59 AM',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// SITES
// ============================================================

class SitesScreen extends StatefulWidget {
  const SitesScreen({super.key});

  @override
  State<SitesScreen> createState() =>
      _SitesScreenState();
}

class _SitesScreenState
    extends State<SitesScreen> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final list = AppData.sites
        .where(
          (site) => site['name']!
              .toLowerCase()
              .contains(query.toLowerCase()),
        )
        .toList();

    return AppShell(
      title: 'Site Coverage',
      selected: 1,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            onChanged: (value) {
              setState(() {
                query = value;
              });
            },
            decoration:
                const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search sites',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(),
            ),
          ),

          ...list.map(
            (site) => SGCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          site['name']!,
                          style:
                              const TextStyle(
                            fontWeight:
                                FontWeight.w700,
                          ),
                        ),
                        Text(
                          site['guards']!,
                        ),
                        Text(
                          site['detail']!,
                          style:
                              const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Status(
                    site['status']!,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// ALERTS
// ============================================================

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Alerts',
      selected: 3,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'All     Missed Shift     Coverage     Incident',
            style: TextStyle(
              color: blue,
              fontWeight: FontWeight.w700,
            ),
          ),

          const Divider(),

          const _Alert(
            'MISSED SHIFT',
            'Raj Kumar',
            'ABC Corporate Office',
            'No check-in detected.',
            red,
          ),

          const _Alert(
            'COVERAGE WARNING',
            'XYZ Apartments',
            'Required guards: 10 · Present guards: 8',
            'Two replacements are needed.',
            yellow,
          ),

          const _Alert(
            'CRITICAL INCIDENT',
            'Unauthorized Entry',
            'ABC Corporate Office',
            'Immediate review required.',
            red,
          ),
        ],
      ),
    );
  }
}

class _Alert extends StatelessWidget {
  final String kind;
  final String name;
  final String site;
  final String detail;
  final Color color;

  const _Alert(
    this.kind,
    this.name,
    this.site,
    this.detail,
    this.color,
  );

  @override
  Widget build(BuildContext context) {
    return SGCard(
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            kind,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 11,
            ),
          ),

          Text(
            name,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),

          Text(site),

          Text(
            detail,
            style: const TextStyle(
              color: Colors.grey,
            ),
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Contact request opened',
                        ),
                      ),
                    );
                  },
                  child: const Text(
                    'CONTACT GUARD',
                  ),
                ),
              ),

              const SizedBox(width: 8),

              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Alert acknowledged',
                        ),
                      ),
                    );
                  },
                  child: const Text(
                    'ACKNOWLEDGE',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================
// INCIDENTS
// ============================================================

class IncidentsScreen extends StatelessWidget {
  const IncidentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Incidents',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'All     Open     Investigating     Resolved',
            style: TextStyle(
              color: blue,
              fontWeight: FontWeight.w700,
            ),
          ),

          const Divider(),

          ...AppData.incidents.map(
            (incident) => SGCard(
              child: ListTile(
                contentPadding:
                    EdgeInsets.zero,
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: Text(
                        incident['title']!,
                      ),
                      content: Text(
                        '${incident['site']}\n'
                        'Reported by ${incident['reporter']} '
                        'at ${incident['time']}',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(
                              context,
                            );
                          },
                          child:
                              const Text('CLOSE'),
                        ),
                      ],
                    ),
                  );
                },
                title: Text(
                  incident['title']!,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  '${incident['site']}\n'
                  'Reported by ${incident['reporter']} · '
                  '${incident['time']}',
                ),
                isThreeLine: true,
                trailing: Column(
                  mainAxisAlignment:
                      MainAxisAlignment.center,
                  children: [
                    Status(
                      incident['severity']!,
                    ),
                    Status(
                      incident['status']!,
                    ),
                  ],
                ),
              ),
            ),
          ),

          PrimaryButton(
            'REPORT INCIDENT',
            onPressed: () {
              Navigator.pushNamed(
                context,
                '/incidents/report',
              );
            },
          ),
        ],
      ),
    );
  }
}

// ============================================================
// INCIDENT FORM
// ============================================================

class IncidentFormScreen
    extends StatefulWidget {
  const IncidentFormScreen({super.key});

  @override
  State<IncidentFormScreen> createState() =>
      _IncidentFormScreenState();
}

class _IncidentFormScreenState
    extends State<IncidentFormScreen> {
  String site = 'ABC Corporate Office';
  String type = 'Unauthorized Entry';
  String severity = 'High';

  final description =
      TextEditingController(
    text:
        'Unknown person attempted to enter restricted area. Immediate action taken.',
  );

  Future<void> send() async {
    await AppData.addIncident({
      'title': type,
      'site': site,
      'reporter': 'Raj Kumar',
      'time': '10:42 PM',
      'severity': severity,
      'status': 'Open',
      'description': description.text,
    });

    await AppData.audit(
      'Reported incident',
      site,
    );

    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Incident submitted successfully',
          ),
        ),
      );

      Navigator.pushReplacementNamed(
        context,
        '/incidents',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Report Incident',
      back: true,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Select(
            label: 'Site',
            value: site,
            items: AppData.sites
                .map((site) => site['name']!)
                .toList(),
            change: (value) {
              setState(() {
                site = value;
              });
            },
          ),

          _Select(
            label: 'Incident Type',
            value: type,
            items: const [
              'Unauthorized Entry',
              'Property Damage',
              'Visitor Issue',
            ],
            change: (value) {
              setState(() {
                type = value;
              });
            },
          ),

          _Select(
            label: 'Severity',
            value: severity,
            items: const [
              'Low',
              'Medium',
              'High',
              'Critical',
            ],
            change: (value) {
              setState(() {
                severity = value;
              });
            },
          ),

          const Row(
            children: [
              Expanded(
                child: _Field(
                  'Date',
                  '12 Aug 2026',
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _Field(
                  'Time',
                  '10:42 PM',
                ),
              ),
            ],
          ),

          const Text(
            'Description',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 6),

          TextField(
            controller: description,
            maxLines: 4,
            decoration:
                const InputDecoration(
              border: OutlineInputBorder(),
              filled: true,
              fillColor: Colors.white,
            ),
          ),

          const SizedBox(height: 14),

          const _Field(
            'Reporter',
            'Raj Kumar',
          ),

          PrimaryButton(
            'SUBMIT INCIDENT',
            onPressed: send,
          ),
        ],
      ),
    );
  }
}

// ============================================================
// NOTIFICATIONS
// ============================================================

class NotificationsScreen
    extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Notifications',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Today',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),

          const _Notification(
            'Missed Check-In',
            'Raj Kumar has not checked in at ABC Corporate Office.',
            '08:15 AM',
            red,
          ),

          const _Notification(
            'Coverage Warning',
            'XYZ Apartments is currently at 80% coverage.',
            '08:18 AM',
            yellow,
          ),

          const _Notification(
            'New Shift Assigned',
            'You have been assigned to Tech Park.',
            '07:30 AM',
            blue,
          ),

          const SizedBox(height: 12),

          const Text(
            'Yesterday',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),

          const _Notification(
            'Critical Incident Reported',
            'Critical incident reported at ABC Corporate Office.',
            '06:42 AM',
            red,
          ),
        ],
      ),
    );
  }
}

class _Notification
    extends StatelessWidget {
  final String title;
  final String message;
  final String time;
  final Color color;

  const _Notification(
    this.title,
    this.message,
    this.time,
    this.color,
  );

  @override
  Widget build(BuildContext context) {
    return SGCard(
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.notifications_active_outlined,
            color: color,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(message),
                Text(
                  time,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// AUDIT
// ============================================================

class AuditScreen extends StatelessWidget {
  const AuditScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Audit Trail',
      back: true,
      selected: 4,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'All     Shifts     Attendance     Incidents',
            style: TextStyle(
              color: blue,
              fontWeight: FontWeight.w700,
            ),
          ),

          const Divider(),

          const Text(
            '12 Aug 2026',
            style: TextStyle(
              color: Colors.grey,
            ),
          ),

          const _Audit(
            '08:18 AM',
            'SYSTEM',
            'Missed shift detected',
            'Raj Kumar - ABC Corporate Office',
          ),

          const _Audit(
            '08:03 AM',
            'Raj Kumar',
            'Checked out',
            'ABC Corporate Office',
          ),

          const _Audit(
            '07:56 AM',
            'Raj Kumar',
            'Checked in',
            'ABC Corporate Office',
          ),

          const _Audit(
            '07:30 AM',
            'Admin',
            'Created shift',
            'Raj Kumar - ABC Corporate Office',
          ),
        ],
      ),
    );
  }
}

class _Audit extends StatelessWidget {
  final String time;
  final String actor;
  final String action;
  final String detail;

  const _Audit(
    this.time,
    this.actor,
    this.action,
    this.detail,
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 10,
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.circle,
            color: blue,
            size: 13,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  time,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 11,
                  ),
                ),
                Text(
                  '$actor · $action',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  detail,
                  style: const TextStyle(
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}