import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import 'connect_store.dart';
import 'models.dart';

const _forest = Color(0xFF174C37);
const _green = Color(0xFF4D8B58);
const _lightGreen = Color(0xFFE8F1E5);
const _cream = Color(0xFFFAF8F1);
const _categories = [
  'Vegetables',
  'Fruits',
  'Grains',
  'Dairy',
  'Herbs',
  'Other',
];

void main() => runApp(const ConnectApp());

class ConnectApp extends StatefulWidget {
  const ConnectApp({super.key});

  @override
  State<ConnectApp> createState() => _ConnectAppState();
}

class _ConnectAppState extends State<ConnectApp> {
  late final Future<ConnectStore> _store = ConnectStore.load();

  @override
  Widget build(BuildContext context) => FutureBuilder<ConnectStore>(
    future: _store,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return MaterialApp(
          home: Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Could not load Connect: ${snapshot.error}'),
              ),
            ),
          ),
        );
      }
      if (!snapshot.hasData) {
        return MaterialApp(
          theme: _theme(Brightness.light),
          home: const ConnectSplash(),
        );
      }
      final store = snapshot.data!;
      return AnimatedBuilder(
        animation: store,
        builder: (context, _) => MaterialApp(
          title: 'CONNECT',
          debugShowCheckedModeBanner: false,
          theme: _theme(store.darkMode ? Brightness.dark : Brightness.light),
          home: store.currentUser != null
              ? ConnectHome(store: store)
              : store.onboardingComplete
              ? AuthPage(store: store)
              : OnboardingPage(store: store),
        ),
      );
    },
  );

  ThemeData _theme(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _forest,
      brightness: brightness,
      surface: brightness == Brightness.light
          ? _cream
          : const Color(0xFF151B17),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: brightness == Brightness.light
            ? _forest
            : scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: brightness == Brightness.light ? Colors.white : scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: brightness == Brightness.light
                ? const Color(0xFFEAECE6)
                : scheme.outlineVariant,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: brightness == Brightness.light
            ? Colors.white
            : scheme.surfaceContainerHighest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _green, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: _forest,
          foregroundColor: Colors.white,
          minimumSize: const Size(48, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    );
  }
}

class ConnectSplash extends StatelessWidget {
  const ConnectSplash({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_forest, Color(0xFF32714B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ConnectMark(size: 88, inverse: true),
            SizedBox(height: 18),
            Text(
              'CONNECT',
              style: TextStyle(
                color: Colors.white,
                fontSize: 31,
                fontWeight: FontWeight.w800,
                letterSpacing: 3,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Connecting small farmers to local buyers.',
              style: TextStyle(color: Colors.white70),
            ),
            SizedBox(height: 34),
            SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class ConnectMark extends StatelessWidget {
  const ConnectMark({super.key, this.size = 45, this.inverse = false});

  final double size;
  final bool inverse;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: inverse ? Colors.white.withValues(alpha: .16) : _lightGreen,
      borderRadius: BorderRadius.circular(size * .3),
    ),
    child: Icon(
      Icons.eco_rounded,
      size: size * .57,
      color: inverse ? Colors.white : _forest,
    ),
  );
}

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({required this.store, super.key});

  final ConnectStore store;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _pages = const [
    _OnboardingContent(
      icon: Icons.spa_rounded,
      title: 'Good food, closer to home',
      body: 'Discover fresh harvests listed by the farmers who grew them, right in your neighbourhood.',
      color: Color(0xFFE8F1E5),
    ),
    _OnboardingContent(
      icon: Icons.storefront_rounded,
      title: 'A fairer way to trade',
      body: 'Farmers set their own prices and update what is left. Buyers know what is fresh and available.',
      color: Color(0xFFF5EDDB),
    ),
    _OnboardingContent(
      icon: Icons.location_on_rounded,
      title: 'Meet at the farm gate',
      body: 'See village and pickup details, then ask the farmer directly about the quantity you need.',
      color: Color(0xFFE6F0ED),
    ),
  ];
  final _controller = PageController();
  int _index = 0;

  Future<void> _finish() async {
    await widget.store.completeOnboarding();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
            child: Column(
              children: [
                Row(
                  children: [
                    const ConnectMark(size: 38),
                    const SizedBox(width: 10),
                    const Text(
                      'CONNECT',
                      style: TextStyle(
                        color: _forest,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.3,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: _finish,
                      child: Text(_index == 2 ? 'Welcome' : 'Skip'),
                    ),
                  ],
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: _pages.length,
                    onPageChanged: (value) => setState(() => _index = value),
                    itemBuilder: (context, index) =>
                        _OnboardingSlide(content: _pages[index]),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _pages.length,
                    (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: index == _index ? 24 : 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: index == _index
                            ? _forest
                            : const Color(0xFFAFCBB5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      if (_index == _pages.length - 1) {
                        _finish();
                      } else {
                        _controller.nextPage(
                          duration: const Duration(milliseconds: 260),
                          curve: Curves.easeOut,
                        );
                      }
                    },
                    child: Text(
                      _index == _pages.length - 1 ? 'Get started' : 'Continue',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _OnboardingContent {
  const _OnboardingContent({
    required this.icon,
    required this.title,
    required this.body,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String body;
  final Color color;
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({required this.content});

  final _OnboardingContent content;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Container(
        width: 228,
        height: 228,
        decoration: BoxDecoration(
          color: content.color,
          borderRadius: BorderRadius.circular(76),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(content.icon, size: 112, color: _forest),
            const Positioned(
              bottom: 35,
              right: 32,
              child: Icon(
                Icons.wb_sunny_rounded,
                size: 38,
                color: Color(0xFFC98E36),
              ),
            ),
            const Positioned(
              top: 28,
              left: 32,
              child: Icon(Icons.auto_awesome_rounded, size: 24, color: _green),
            ),
          ],
        ),
      ),
      const SizedBox(height: 42),
      Text(
        content.title,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineSmall
            ?.copyWith(color: _forest, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 14),
      Text(
        content.body,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
      ),
    ],
  );
}

class AuthPage extends StatefulWidget {
  const AuthPage({required this.store, super.key});

  final ConnectStore store;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _phone = TextEditingController();
  final _village = TextEditingController();
  final _district = TextEditingController();
  final _pickup = TextEditingController();
  bool _registering = false;
  bool _busy = false;
  bool _obscurePassword = true;
  UserRole _role = UserRole.buyer;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _phone.dispose();
    _village.dispose();
    _district.dispose();
    _pickup.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);
    try {
      if (_registering) {
        await widget.store.register(
          name: _name.text,
          email: _email.text,
          password: _password.text,
          phone: _phone.text,
          role: _role,
          village: _village.text,
          district: _district.text,
          pickupLocation: _pickup.text,
        );
      } else {
        await widget.store.login(
          email: _email.text,
          password: _password.text,
          role: _role,
        );
      }
    } catch (error) {
      if (mounted) _showMessage(context, _readableError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? _required(String? value) => value == null || value.trim().isEmpty
      ? 'Please fill in this field.'
      : null;

  String? _emailValidation(String? value) {
    if (value == null ||
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 30, 24, 32),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ConnectMark(size: 54),
                  const SizedBox(height: 24),
                  Text(
                    _registering
                        ? 'Join your local food community'
                        : 'Welcome to CONNECT',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(color: _forest, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _registering
                        ? 'Create an account to start connecting.'
                        : 'Fresh from nearby farms, direct to you.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 26),
                  Text('I am a', style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: 9),
                  SegmentedButton<UserRole>(
                    segments: const [
                      ButtonSegment(
                        value: UserRole.buyer,
                        label: Text('Buyer'),
                        icon: Icon(Icons.shopping_basket_outlined),
                      ),
                      ButtonSegment(
                        value: UserRole.farmer,
                        label: Text('Farmer'),
                        icon: Icon(Icons.agriculture_outlined),
                      ),
                    ],
                    selected: {_role},
                    onSelectionChanged: (selection) =>
                        setState(() => _role = selection.first),
                  ),
                  if (_registering) ...[
                    const SizedBox(height: 18),
                    _Field(
                      controller: _name,
                      label: 'Full name',
                      icon: Icons.person_outline,
                      validator: _required,
                      textCapitalization: TextCapitalization.words,
                    ),
                  ],
                  const SizedBox(height: 14),
                  _Field(
                    controller: _email,
                    label: 'Email address',
                    icon: Icons.email_outlined,
                    validator: _emailValidation,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 14),
                  _Field(
                    controller: _password,
                    label: 'Password',
                    icon: Icons.lock_outline,
                    validator: (value) {
                      if (value == null || value.length < 8) {
                        return 'Use at least 8 characters.';
                      }
                      return null;
                    },
                    obscureText: _obscurePassword,
                    suffix: IconButton(
                      tooltip: _obscurePassword
                          ? 'Show password'
                          : 'Hide password',
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                  if (_registering) ...[
                    const SizedBox(height: 14),
                    _Field(
                      controller: _phone,
                      label: 'Phone number',
                      icon: Icons.phone_outlined,
                      validator: _required,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _Field(
                            controller: _village,
                            label: 'Village / town',
                            icon: Icons.holiday_village_outlined,
                            validator: _required,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _Field(
                            controller: _district,
                            label: 'District',
                            icon: Icons.map_outlined,
                            validator: _required,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _Field(
                      controller: _pickup,
                      label: 'Pickup location',
                      icon: Icons.location_on_outlined,
                      validator: _required,
                    ),
                  ],
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _busy ? null : _submit,
                      child: _busy
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(_registering ? 'Create account' : 'Sign in'),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: TextButton(
                      onPressed: () =>
                          setState(() => _registering = !_registering),
                      child: Text(
                        _registering
                            ? 'Already have an account? Sign in'
                            : 'New to CONNECT? Create an account',
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const _LocalDataNote(),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.label,
    required this.icon,
    this.validator,
    this.keyboardType,
    this.obscureText = false,
    this.suffix,
    this.textCapitalization = TextCapitalization.none,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffix;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    validator: validator,
    keyboardType: keyboardType,
    obscureText: obscureText,
    textCapitalization: textCapitalization,
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      suffixIcon: suffix,
    ),
  );
}

class _LocalDataNote extends StatelessWidget {
  const _LocalDataNote();

  @override
  Widget build(BuildContext context) => Text(
    'Your account and listings are saved on this device.',
    textAlign: TextAlign.center,
    style: Theme.of(context).textTheme.bodySmall,
  );
}

enum _Section {
  home,
  marketplace,
  produce,
  enquiries,
  notifications,
  pickup,
  profile,
  settings,
}

class ConnectHome extends StatefulWidget {
  const ConnectHome({required this.store, super.key});

  final ConnectStore store;

  @override
  State<ConnectHome> createState() => _ConnectHomeState();
}

class _ConnectHomeState extends State<ConnectHome> {
  _Section _section = _Section.home;

  ConnectUser get _user => widget.store.currentUser!;
  bool get _farmer => _user.role == UserRole.farmer;

  String get _title => switch (_section) {
    _Section.home => 'Home',
    _Section.marketplace => 'Marketplace',
    _Section.produce => 'My produce',
    _Section.enquiries => 'Enquiries',
    _Section.notifications => 'Notifications',
    _Section.pickup => 'Pickup location',
    _Section.profile => 'My profile',
    _Section.settings => 'Settings',
  };

  void _navigate(_Section section) {
    Navigator.of(context).maybePop();
    setState(() => _section = section);
    if (section == _Section.notifications) {
      unawaited(widget.store.markNotificationsRead());
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomSections = _farmer
        ? const [
            _Section.home,
            _Section.produce,
            _Section.enquiries,
            _Section.profile,
          ]
        : const [
            _Section.home,
            _Section.marketplace,
            _Section.enquiries,
            _Section.profile,
          ];
    final selectedIndex = bottomSections.indexOf(_section);
    final unread = widget.store.notifications
        .where((item) => item.recipientId == _user.id && !item.isRead)
        .length;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'CONNECT',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: _forest,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.4,
              ),
            ),
            Text(_title, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => _navigate(_Section.notifications),
            icon: Badge(
              isLabelVisible: unread > 0,
              label: Text('$unread'),
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: _ConnectDrawer(
        user: _user,
        current: _section,
        onSelect: _navigate,
      ),
      body: switch (_section) {
        _Section.home => _DashboardPage(
          store: widget.store,
          onNavigate: _navigate,
          onAddProduce: () => _showProduceForm(context, widget.store),
        ),
        _Section.marketplace => MarketplacePage(store: widget.store),
        _Section.produce => ProducePage(store: widget.store),
        _Section.enquiries => EnquiriesPage(store: widget.store),
        _Section.notifications => NotificationsPage(store: widget.store),
        _Section.pickup => PickupPage(
          store: widget.store,
          onEditProfile: () => _showProfileForm(context, widget.store),
        ),
        _Section.profile => ProfilePage(
          store: widget.store,
          onEdit: () => _showProfileForm(context, widget.store),
        ),
        _Section.settings => SettingsPage(store: widget.store),
      },
      floatingActionButton: _farmer && _section == _Section.produce
          ? FloatingActionButton.extended(
              onPressed: () => _showProduceForm(context, widget.store),
              backgroundColor: _forest,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Add produce'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex < 0 ? 0 : selectedIndex,
        onDestinationSelected: (index) => _navigate(bottomSections[index]),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(
              _farmer ? Icons.inventory_2_outlined : Icons.storefront_outlined,
            ),
            selectedIcon: Icon(
              _farmer ? Icons.inventory_2_rounded : Icons.storefront_rounded,
            ),
            label: _farmer ? 'Produce' : 'Browse',
          ),
          const NavigationDestination(
            icon: Icon(Icons.forum_outlined),
            selectedIcon: Icon(Icons.forum_rounded),
            label: 'Enquiries',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _ConnectDrawer extends StatelessWidget {
  const _ConnectDrawer({
    required this.user,
    required this.current,
    required this.onSelect,
  });

  final ConnectUser user;
  final _Section current;
  final ValueChanged<_Section> onSelect;

  @override
  Widget build(BuildContext context) {
    final sections = [
      (_Section.home, Icons.home_outlined, 'Home'),
      (_Section.marketplace, Icons.storefront_outlined, 'Marketplace'),
      if (user.role == UserRole.farmer)
        (_Section.produce, Icons.inventory_2_outlined, 'My produce'),
      (_Section.enquiries, Icons.forum_outlined, 'Enquiries'),
      (_Section.notifications, Icons.notifications_outlined, 'Notifications'),
      (_Section.pickup, Icons.location_on_outlined, 'Pickup location'),
      (_Section.profile, Icons.person_outline_rounded, 'My profile'),
      (_Section.settings, Icons.settings_outlined, 'Settings'),
    ];
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 16, 22),
              child: Row(
                children: [
                  const ConnectMark(size: 48),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          user.role == UserRole.farmer
                              ? 'Farmer account'
                              : 'Buyer account',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 10),
                children: [
                  for (final item in sections)
                    ListTile(
                      leading: Icon(item.$2),
                      title: Text(item.$3),
                      selected: current == item.$1,
                      selectedColor: _forest,
                      selectedTileColor: _lightGreen,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      onTap: () => onSelect(item.$1),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
              child: const Text(
                'Connecting small farmers to local buyers.',
                style: TextStyle(color: _green, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardPage extends StatelessWidget {
  const _DashboardPage({
    required this.store,
    required this.onNavigate,
    required this.onAddProduce,
  });

  final ConnectStore store;
  final ValueChanged<_Section> onNavigate;
  final VoidCallback onAddProduce;

  @override
  Widget build(BuildContext context) {
    final user = store.currentUser!;
    return user.role == UserRole.farmer
        ? _FarmerDashboard(
            store: store,
            user: user,
            onNavigate: onNavigate,
            onAddProduce: onAddProduce,
          )
        : _BuyerDashboard(store: store, user: user, onNavigate: onNavigate);
  }
}

class _FarmerDashboard extends StatelessWidget {
  const _FarmerDashboard({
    required this.store,
    required this.user,
    required this.onNavigate,
    required this.onAddProduce,
  });

  final ConnectStore store;
  final ConnectUser user;
  final ValueChanged<_Section> onNavigate;
  final VoidCallback onAddProduce;

  @override
  Widget build(BuildContext context) {
    final listings = store.produce
        .where((item) => item.farmerId == user.id)
        .toList();
    final pending = store.enquiries
        .where((item) => item.farmerId == user.id && item.status == 'pending')
        .length;
    return _PageList(
      children: [
        _WelcomeBanner(
          eyebrow: 'YOUR FARM, YOUR MARKET',
          title: 'Good day, ${user.name.split(' ').first}',
          subtitle: 'Your next local customer is just around the corner.',
          icon: Icons.agriculture_rounded,
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.inventory_2_outlined,
                label: 'Active listings',
                value: '${listings.where((item) => item.quantity > 0).length}',
                tint: _lightGreen,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: Icons.mark_chat_unread_outlined,
                label: 'New enquiries',
                value: '$pending',
                tint: const Color(0xFFFFF0D9),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _SectionHeading(
          title: 'Your marketplace',
          actionLabel: 'View listings',
          onAction: () => onNavigate(_Section.produce),
        ),
        const SizedBox(height: 12),
        if (listings.isEmpty)
          _EmptyCard(
            icon: Icons.eco_outlined,
            title: 'Your first listing starts here',
            body: 'Add today’s harvest so nearby buyers can find it.',
            action: 'Add produce',
            onAction: onAddProduce,
          )
        else ...[
          for (final item in listings.take(3)) ...[
            _ProduceCard(
              item: item,
              farmer: user,
              onTap: () => onNavigate(_Section.produce),
            ),
            const SizedBox(height: 12),
          ],
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onAddProduce,
              icon: const Icon(Icons.add),
              label: const Text('Add another listing'),
            ),
          ),
        ],
        const SizedBox(height: 12),
        _TipCard(
          icon: Icons.lightbulb_outline_rounded,
          title: 'A quick tip',
          body: 'Keep your remaining quantity and pickup details up to date.',
        ),
      ],
    );
  }
}

class _BuyerDashboard extends StatelessWidget {
  const _BuyerDashboard({
    required this.store,
    required this.user,
    required this.onNavigate,
  });

  final ConnectStore store;
  final ConnectUser user;
  final ValueChanged<_Section> onNavigate;

  @override
  Widget build(BuildContext context) {
    final nearby = store.produce
        .where(
          (item) =>
              item.quantity > 0 &&
              item.farmerId != user.id &&
              (user.district.isEmpty ||
                  item.district.toLowerCase() == user.district.toLowerCase()),
        )
        .toList();
    final listings = nearby.isEmpty
        ? store.produce
              .where((item) => item.quantity > 0 && item.farmerId != user.id)
              .toList()
        : nearby;
    return _PageList(
      children: [
        _WelcomeBanner(
          eyebrow: 'GOOD FOOD, GROWN NEARBY',
          title: 'Hello, ${user.name.split(' ').first}',
          subtitle: 'Meet the growers behind your everyday food.',
          icon: Icons.wb_sunny_outlined,
        ),
        const SizedBox(height: 18),
        InkWell(
          onTap: () => onNavigate(_Section.marketplace),
          borderRadius: BorderRadius.circular(16),
          child: IgnorePointer(
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search produce or a village',
                prefixIcon: Icon(Icons.search_rounded),
                suffixIcon: Icon(Icons.tune_rounded),
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        _SectionHeading(
          title: 'Browse categories',
          actionLabel: 'See all',
          onAction: () => onNavigate(_Section.marketplace),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final item in [
                ('Vegetables', Icons.grass_rounded),
                ('Fruits', Icons.favorite_rounded),
                ('Grains', Icons.grain_rounded),
                ('Dairy', Icons.water_drop_outlined),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    avatar: Icon(item.$2, size: 17, color: _forest),
                    label: Text(item.$1),
                    onPressed: () => onNavigate(_Section.marketplace),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        _SectionHeading(
          title: 'Fresh near you',
          actionLabel: 'View all',
          onAction: () => onNavigate(_Section.marketplace),
        ),
        const SizedBox(height: 12),
        if (listings.isEmpty)
          const _EmptyCard(
            icon: Icons.storefront_outlined,
            title: 'Your marketplace is ready',
            body: 'Local farmers’ new listings will show up here.',
          )
        else
          for (final item in listings.take(4)) ...[
            _ProduceCard(
              item: item,
              farmer: store.userById(item.farmerId),
              onTap: () => _showProduceDetails(context, store, item),
            ),
            const SizedBox(height: 12),
          ],
        const SizedBox(height: 8),
        _TipCard(
          icon: Icons.handshake_outlined,
          title: 'Buy direct from farmers',
          body: 'Send an enquiry to discuss quantity and arrange your pickup.',
        ),
      ],
    );
  }
}

class _PageList extends StatelessWidget {
  const _PageList({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 760),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
        children: children,
      ),
    ),
  );
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      gradient: const LinearGradient(
        colors: [_forest, Color(0xFF32714B)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow,
                style: const TextStyle(
                  color: Color(0xFFD5E7D2),
                  fontWeight: FontWeight.w700,
                  fontSize: 10,
                  letterSpacing: 1.3,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                subtitle,
                style: const TextStyle(color: Colors.white70, height: 1.35),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .15),
            borderRadius: BorderRadius.circular(19),
          ),
          child: Icon(icon, size: 32, color: Colors.white),
        ),
      ],
    ),
  );
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.tint,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color tint;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: _forest),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w800, color: _forest),
        ),
      ),
      if (actionLabel != null)
        TextButton(onPressed: onAction, child: Text(actionLabel!)),
    ],
  );
}

class _TipCard extends StatelessWidget {
  const _TipCard({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: _lightGreen,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: _forest),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: _forest,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(body, style: const TextStyle(color: _forest, height: 1.4)),
            ],
          ),
        ),
      ],
    ),
  );
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({
    required this.icon,
    required this.title,
    required this.body,
    this.action,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: const BoxDecoration(
              color: _lightGreen,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: _forest, size: 28),
          ),
          const SizedBox(height: 13),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 5),
          Text(body, textAlign: TextAlign.center),
          if (action != null) ...[
            const SizedBox(height: 12),
            FilledButton.tonal(onPressed: onAction, child: Text(action!)),
          ],
        ],
      ),
    ),
  );
}

class MarketplacePage extends StatefulWidget {
  const MarketplacePage({required this.store, super.key});

  final ConnectStore store;

  @override
  State<MarketplacePage> createState() => _MarketplacePageState();
}

class _MarketplacePageState extends State<MarketplacePage> {
  final _search = TextEditingController();
  String _category = 'All';
  String _location = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.store.currentUser!;
    final query = _search.text.trim().toLowerCase();
    final location = _location.trim().toLowerCase();
    final filtered = widget.store.produce.where((item) {
      if (item.quantity <= 0 || item.farmerId == user.id) return false;
      if (_category != 'All' && item.category != _category) return false;
      if (query.isNotEmpty &&
          !'${item.name} ${item.category} ${item.description}'
              .toLowerCase()
              .contains(query)) {
        return false;
      }
      if (location.isNotEmpty &&
          !'${item.village} ${item.district} ${item.pickupLocation}'
              .toLowerCase()
              .contains(location)) {
        return false;
      }
      return true;
    }).toList();
    return _PageList(
      children: [
        const _WelcomeBanner(
          eyebrow: 'FROM LOCAL FARMS',
          title: 'The fresh market',
          subtitle: 'Find today’s harvest and talk directly to its grower.',
          icon: Icons.storefront_rounded,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search produce or category',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _search.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: () {
                      _search.clear();
                      setState(() {});
                    },
                    icon: const Icon(Icons.close),
                  ),
          ),
        ),
        const SizedBox(height: 11),
        TextField(
          onChanged: (value) => setState(() => _location = value),
          decoration: const InputDecoration(
            hintText: 'Village or district',
            prefixIcon: Icon(Icons.location_on_outlined),
          ),
        ),
        const SizedBox(height: 15),
        SizedBox(
          height: 39,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final category in ['All', ..._categories])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: _category == category,
                    onSelected: (_) => setState(() => _category = category),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Text(
                '${filtered.length} ${filtered.length == 1 ? 'listing' : 'listings'}',
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(color: _forest, fontWeight: FontWeight.w700),
              ),
            ),
            const Icon(Icons.tune_rounded, size: 18, color: _green),
            const SizedBox(width: 5),
            const Text('Available now', style: TextStyle(color: _green)),
          ],
        ),
        const SizedBox(height: 10),
        if (filtered.isEmpty)
          _EmptyCard(
            icon: Icons.search_off_rounded,
            title: 'No matching produce yet',
            body: 'Try another search or check back for fresh listings.',
            action:
                query.isNotEmpty || location.isNotEmpty || _category != 'All'
                ? 'Clear filters'
                : null,
            onAction: () {
              _search.clear();
              setState(() {
                _category = 'All';
                _location = '';
              });
            },
          )
        else
          for (final item in filtered) ...[
            _ProduceCard(
              item: item,
              farmer: widget.store.userById(item.farmerId),
              onTap: () => _showProduceDetails(context, widget.store, item),
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

class _ProduceCard extends StatelessWidget {
  const _ProduceCard({
    required this.item,
    required this.farmer,
    required this.onTap,
  });

  final Produce item;
  final ConnectUser? farmer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 142,
            width: double.infinity,
            child: _ProduceArtwork(
              category: item.category,
              imageData: item.imageData,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(15, 13, 15, 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: _forest,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                    Text(
                      '${_money(item.price)} / ${item.unit}',
                      style: const TextStyle(
                        color: _forest,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    const Icon(
                      Icons.inventory_2_outlined,
                      size: 16,
                      color: _green,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${_quantity(item.quantity)} ${item.unit} left',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: _green,
                    ),
                    const SizedBox(width: 3),
                    Flexible(
                      child: Text(
                        '${item.village}, ${item.district}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                Row(
                  children: [
                    const Icon(Icons.person_outline, size: 16, color: _green),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        farmer?.name ?? 'Local farmer',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    Text(
                      'View details',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: _forest,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 3),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 15,
                      color: _forest,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _ProduceArtwork extends StatelessWidget {
  const _ProduceArtwork({required this.category, this.imageData});

  final String category;
  final String? imageData;

  @override
  Widget build(BuildContext context) {
    if (imageData != null) {
      try {
        return Image.memory(
          base64Decode(imageData!),
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _illustration(),
        );
      } on FormatException {
        return _illustration();
      }
    }
    return _illustration();
  }

  Widget _illustration() {
    final icon = switch (category) {
      'Fruits' => Icons.favorite_rounded,
      'Grains' => Icons.grain_rounded,
      'Dairy' => Icons.water_drop_rounded,
      'Herbs' => Icons.spa_rounded,
      'Other' => Icons.agriculture_rounded,
      _ => Icons.eco_rounded,
    };
    final color = switch (category) {
      'Fruits' => const Color(0xFFF5E7D8),
      'Grains' => const Color(0xFFF3EBD4),
      'Dairy' => const Color(0xFFE7EEF3),
      'Herbs' => const Color(0xFFE8F1E5),
      'Other' => const Color(0xFFE6F0ED),
      _ => const Color(0xFFE8F1E5),
    };
    return Container(
      color: color,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            right: 20,
            top: 15,
            child: Icon(
              Icons.wb_sunny_rounded,
              size: 30,
              color: const Color(0xFFC98E36).withValues(alpha: .8),
            ),
          ),
          Icon(icon, size: 76, color: _forest),
          const Positioned(
            bottom: 9,
            left: 14,
            child: Icon(Icons.grass_rounded, size: 40, color: _green),
          ),
          const Positioned(
            bottom: 5,
            right: 24,
            child: Icon(Icons.grass_rounded, size: 33, color: _green),
          ),
        ],
      ),
    );
  }
}

Future<void> _showProduceDetails(
  BuildContext context,
  ConnectStore store,
  Produce item,
) async {
  final farmer = store.userById(item.farmerId);
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 690, maxWidth: 600),
          child: ListView(
            shrinkWrap: true,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: SizedBox(
                  height: 190,
                  child: _ProduceArtwork(
                    category: item.category,
                    imageData: item.imageData,
                  ),
                ),
              ),
              const SizedBox(height: 17),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.name,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: _forest,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                  Text(
                    '${_money(item.price)} / ${item.unit}',
                    style: const TextStyle(
                      color: _forest,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                item.description.isEmpty
                    ? 'Freshly listed by a local farmer.'
                    : item.description,
              ),
              const SizedBox(height: 16),
              _DetailLine(
                icon: Icons.inventory_2_outlined,
                label: 'Available',
                value: '${_quantity(item.quantity)} ${item.unit}',
              ),
              _DetailLine(
                icon: Icons.person_outline,
                label: 'Farmer',
                value: farmer?.name ?? 'Local farmer',
              ),
              _DetailLine(
                icon: Icons.location_on_outlined,
                label: 'Village and district',
                value: '${item.village}, ${item.district}',
              ),
              _DetailLine(
                icon: Icons.place_outlined,
                label: 'Pickup point',
                value: item.pickupLocation,
              ),
              if (farmer?.phone.isNotEmpty == true)
                _DetailLine(
                  icon: Icons.phone_outlined,
                  label: 'Farmer contact',
                  value: farmer!.phone,
                ),
              if (store.currentUser?.role == UserRole.buyer &&
                  store.currentUser?.id != item.farmerId) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: item.quantity <= 0
                        ? null
                        : () {
                            Navigator.pop(sheetContext);
                            _showEnquiryForm(context, store, item);
                          },
                    icon: const Icon(Icons.chat_bubble_outline),
                    label: const Text('Enquire with farmer'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: _green),
        const SizedBox(width: 11),
        SizedBox(
          width: 130,
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

Future<void> _showEnquiryForm(
  BuildContext context,
  ConnectStore store,
  Produce item,
) async {
  await showDialog<void>(
    context: context,
    builder: (_) => _EnquiryDialog(store: store, item: item),
  );
}

class _EnquiryDialog extends StatefulWidget {
  const _EnquiryDialog({required this.store, required this.item});

  final ConnectStore store;
  final Produce item;

  @override
  State<_EnquiryDialog> createState() => _EnquiryDialogState();
}

class _EnquiryDialogState extends State<_EnquiryDialog> {
  final _form = GlobalKey<FormState>();
  final _quantity = TextEditingController(text: '1');
  final _message = TextEditingController();

  @override
  void dispose() {
    _quantity.dispose();
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Ask about ${widget.item.name}'),
    content: Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            controller: _quantity,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Quantity (${widget.item.unit})',
              helperText:
                  'Up to ${_quantityText(widget.item.quantity)} ${widget.item.unit} available',
            ),
            validator: (value) {
              final amount = double.tryParse(value ?? '');
              if (amount == null || !amount.isFinite || amount <= 0) {
                return 'Enter a quantity greater than zero.';
              }
              if (amount > widget.item.quantity) {
                return 'More than the available quantity.';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _message,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Message to the farmer',
              hintText: 'Ask about pickup time or freshness',
            ),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () async {
          if (!(_form.currentState?.validate() ?? false)) return;
          try {
            await widget.store.createEnquiry(
              item: widget.item,
              quantity: double.parse(_quantity.text),
              message: _message.text,
            );
            if (!context.mounted) return;
            _showMessage(context, 'Enquiry sent to the farmer.');
            Navigator.pop(context);
          } catch (error) {
            if (context.mounted) {
              _showMessage(context, _readableError(error));
            }
          }
        },
        child: const Text('Send enquiry'),
      ),
    ],
  );

  String _quantityText(double value) =>
      value == value.roundToDouble() ? value.toInt().toString() : '$value';
}

class ProducePage extends StatelessWidget {
  const ProducePage({required this.store, super.key});

  final ConnectStore store;

  @override
  Widget build(BuildContext context) {
    final user = store.currentUser!;
    final listings = store.produce
        .where((item) => item.farmerId == user.id)
        .toList();
    return _PageList(
      children: [
        _WelcomeBanner(
          eyebrow: 'YOUR FARM, YOUR PRICE',
          title: 'My produce',
          subtitle:
              '${listings.length} ${listings.length == 1 ? 'listing' : 'listings'} · Update quantity anytime.',
          icon: Icons.inventory_2_rounded,
        ),
        const SizedBox(height: 16),
        if (listings.isEmpty)
          const _EmptyCard(
            icon: Icons.eco_outlined,
            title: 'Nothing listed yet',
            body: 'Add a produce listing to reach nearby buyers.',
          )
        else
          for (final item in listings) ...[
            _ManageProduceCard(store: store, item: item),
            const SizedBox(height: 12),
          ],
        const SizedBox(height: 70),
      ],
    );
  }
}

class _ManageProduceCard extends StatelessWidget {
  const _ManageProduceCard({required this.store, required this.item});

  final ConnectStore store;
  final Produce item;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        SizedBox(
          height: 122,
          width: double.infinity,
          child: _ProduceArtwork(
            category: item.category,
            imageData: item.imageData,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.name,
                      style: const TextStyle(
                        color: _forest,
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit listing',
                    onPressed: () =>
                        _showProduceForm(context, store, existing: item),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                  IconButton(
                    tooltip: 'Delete listing',
                    onPressed: () => _confirmDelete(context, store, item),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
              Text('${_money(item.price)} / ${item.unit}  ·  ${item.category}'),
              const SizedBox(height: 13),
              Row(
                children: [
                  const Icon(
                    Icons.inventory_2_outlined,
                    size: 18,
                    color: _green,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      '${_quantity(item.quantity)} ${item.unit} left',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _showQuantityDialog(context, store, item),
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Update'),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                '${item.pickupLocation}, ${item.village}, ${item.district}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

Future<void> _showQuantityDialog(
  BuildContext context,
  ConnectStore store,
  Produce item,
) async {
  await showDialog<void>(
    context: context,
    builder: (_) => _QuantityDialog(store: store, item: item),
  );
}

class _QuantityDialog extends StatefulWidget {
  const _QuantityDialog({required this.store, required this.item});

  final ConnectStore store;
  final Produce item;

  @override
  State<_QuantityDialog> createState() => _QuantityDialogState();
}

class _QuantityDialogState extends State<_QuantityDialog> {
  final _form = GlobalKey<FormState>();
  late final _quantity = TextEditingController(
    text: _quantityText(widget.item.quantity),
  );

  @override
  void dispose() {
    _quantity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Update ${widget.item.name} quantity'),
    content: Form(
      key: _form,
      child: TextFormField(
        controller: _quantity,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: 'Remaining (${widget.item.unit})',
        ),
        validator: (value) {
          final amount = double.tryParse(value ?? '');
          if (amount == null || !amount.isFinite || amount < 0) {
            return 'Enter a finite quantity of zero or more.';
          }
          return null;
        },
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () async {
          if (!(_form.currentState?.validate() ?? false)) return;
          try {
            await widget.store.updateQuantity(
              widget.item.id,
              double.parse(_quantity.text),
            );
            if (context.mounted) Navigator.pop(context);
          } catch (error) {
            if (context.mounted) {
              _showMessage(context, _readableError(error));
            }
          }
        },
        child: const Text('Save quantity'),
      ),
    ],
  );

  String _quantityText(double value) =>
      value == value.roundToDouble() ? value.toInt().toString() : '$value';
}

Future<void> _confirmDelete(
  BuildContext context,
  ConnectStore store,
  Produce item,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Remove this listing?'),
      content: Text('${item.name} will no longer appear in the marketplace.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Keep listing'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Remove'),
        ),
      ],
    ),
  );
  if (confirmed != true) return;
  try {
    await store.deleteProduce(item.id);
  } catch (error) {
    if (context.mounted) _showMessage(context, _readableError(error));
  }
}

Future<void> _showProduceForm(
  BuildContext context,
  ConnectStore store, {
  Produce? existing,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _ProduceForm(store: store, existing: existing),
  );
}

class _ProduceForm extends StatefulWidget {
  const _ProduceForm({required this.store, this.existing});

  final ConnectStore store;
  final Produce? existing;

  @override
  State<_ProduceForm> createState() => _ProduceFormState();
}

class _ProduceFormState extends State<_ProduceForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _description = TextEditingController(
    text: widget.existing?.description,
  );
  late final _price = TextEditingController(
    text: widget.existing?.price.toString(),
  );
  late final _quantity = TextEditingController(
    text: widget.existing?.quantity.toString(),
  );
  late final _village = TextEditingController(
    text: widget.existing?.village ?? widget.store.currentUser?.village,
  );
  late final _district = TextEditingController(
    text: widget.existing?.district ?? widget.store.currentUser?.district,
  );
  late final _pickup = TextEditingController(
    text:
        widget.existing?.pickupLocation ??
        widget.store.currentUser?.pickupLocation,
  );
  String _category = 'Vegetables';
  String _unit = 'kg';
  String? _imageData;
  bool _removeImage = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _category = widget.existing?.category ?? _category;
    _unit = widget.existing?.unit ?? _unit;
    _imageData = widget.existing?.imageData;
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _price.dispose();
    _quantity.dispose();
    _village.dispose();
    _district.dispose();
    _pickup.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Required.' : null;

  String? _positiveNumber(String? value) {
    final number = double.tryParse(value ?? '');
    if (number == null || !number.isFinite || number <= 0) {
      return 'Enter a number greater than zero.';
    }
    return null;
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      imageQuality: 75,
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    if (mounted) {
      setState(() {
        _imageData = base64Encode(bytes);
        _removeImage = false;
      });
    }
  }

  Future<void> _save() async {
    if (_saving || !(_form.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      await widget.store.saveProduce(
        id: widget.existing?.id,
        name: _name.text,
        category: _category,
        description: _description.text,
        price: double.parse(_price.text),
        quantity: double.parse(_quantity.text),
        unit: _unit,
        village: _village.text,
        district: _district.text,
        pickupLocation: _pickup.text,
        imageData: _imageData,
        clearImage: _removeImage,
      );
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) _showMessage(context, _readableError(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottom),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Form(
            key: _form,
            child: ListView(
              shrinkWrap: true,
              children: [
                Text(
                  widget.existing == null
                      ? 'List your produce'
                      : 'Edit listing',
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(color: _forest, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                const Text('Let nearby buyers know what is fresh today.'),
                const SizedBox(height: 16),
                InkWell(
                  onTap: _pickImage,
                  borderRadius: BorderRadius.circular(16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      height: 150,
                      child: _imageData == null
                          ? _ProduceArtwork(category: _category)
                          : _ProduceArtwork(
                              category: _category,
                              imageData: _imageData,
                            ),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Wrap(
                    spacing: 8,
                    children: [
                      TextButton.icon(
                        onPressed: _pickImage,
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('Choose a photo'),
                      ),
                      if (_imageData != null)
                        TextButton(
                          onPressed: () => setState(() {
                            _imageData = null;
                            _removeImage = true;
                          }),
                          child: const Text('Remove'),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _name,
                  validator: _required,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Produce name',
                    prefixIcon: Icon(Icons.eco_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: [
                    for (final item in _categories)
                      DropdownMenuItem(value: item, child: Text(item)),
                  ],
                  onChanged: (value) =>
                      setState(() => _category = value ?? _category),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _price,
                        validator: _positiveNumber,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Price per unit (₹)',
                          prefixIcon: Icon(Icons.currency_rupee_rounded),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _quantity,
                        validator: _positiveNumber,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Quantity left',
                          prefixIcon: Icon(Icons.inventory_2_outlined),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _unit,
                  decoration: const InputDecoration(
                    labelText: 'Unit',
                    prefixIcon: Icon(Icons.scale_outlined),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'kg',
                      child: Text('Kilograms (kg)'),
                    ),
                    DropdownMenuItem(value: 'bag', child: Text('Bag')),
                    DropdownMenuItem(value: 'piece', child: Text('Piece')),
                    DropdownMenuItem(value: 'dozen', child: Text('Dozen')),
                    DropdownMenuItem(value: 'litre', child: Text('Litre')),
                  ],
                  onChanged: (value) => setState(() => _unit = value ?? _unit),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _description,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Description (optional)',
                    prefixIcon: Icon(Icons.notes_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Pickup details',
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(color: _forest, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _village,
                        validator: _required,
                        decoration: const InputDecoration(labelText: 'Village'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _district,
                        validator: _required,
                        decoration: const InputDecoration(
                          labelText: 'District',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _pickup,
                  validator: _required,
                  decoration: const InputDecoration(
                    labelText: 'Pickup point or directions',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(
                    _saving
                        ? 'Saving…'
                        : widget.existing == null
                        ? 'Publish listing'
                        : 'Save changes',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class EnquiriesPage extends StatelessWidget {
  const EnquiriesPage({required this.store, super.key});

  final ConnectStore store;

  @override
  Widget build(BuildContext context) {
    final user = store.currentUser!;
    final isFarmer = user.role == UserRole.farmer;
    final requests = store.enquiries
        .where(
          (item) =>
              isFarmer ? item.farmerId == user.id : item.buyerId == user.id,
        )
        .toList();
    return _PageList(
      children: [
        _WelcomeBanner(
          eyebrow: isFarmer
              ? 'DIRECT FROM YOUR CUSTOMERS'
              : 'YOUR FARM CONNECTIONS',
          title: isFarmer ? 'Buyer enquiries' : 'My enquiries',
          subtitle: isFarmer
              ? 'Respond to requests and confirm what you can provide.'
              : 'Keep track of your conversations with local farmers.',
          icon: Icons.forum_rounded,
        ),
        const SizedBox(height: 16),
        if (requests.isEmpty)
          _EmptyCard(
            icon: Icons.chat_bubble_outline_rounded,
            title: 'No enquiries yet',
            body: isFarmer
                ? 'When buyers ask about your produce, their messages will appear here.'
                : 'Find something fresh in the marketplace and ask the farmer directly.',
            action: isFarmer ? null : 'Browse marketplace',
            onAction: isFarmer
                ? null
                : () {
                    final state = context
                        .findAncestorStateOfType<_ConnectHomeState>();
                    state?._navigate(_Section.marketplace);
                  },
          )
        else
          for (final request in requests) ...[
            _EnquiryCard(store: store, enquiry: request, isFarmer: isFarmer),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

class _EnquiryCard extends StatelessWidget {
  const _EnquiryCard({
    required this.store,
    required this.enquiry,
    required this.isFarmer,
  });

  final ConnectStore store;
  final BuyerEnquiry enquiry;
  final bool isFarmer;

  @override
  Widget build(BuildContext context) {
    final contactId = isFarmer ? enquiry.buyerId : enquiry.farmerId;
    final contact = store.userById(contactId);
    final statusColor = switch (enquiry.status) {
      'accepted' => _green,
      'rejected' => Colors.red.shade700,
      _ => const Color(0xFF9A6B16),
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    enquiry.produceName,
                    style: const TextStyle(
                      color: _forest,
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    enquiry.status[0].toUpperCase() +
                        enquiry.status.substring(1),
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            Text(
              '${isFarmer ? 'Buyer' : 'Farmer'}: ${contact?.name ?? 'Account'} · ${_quantity(enquiry.quantity)} requested',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            if (enquiry.message.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('“${enquiry.message}”'),
            ],
            if (contact?.phone.isNotEmpty == true) ...[
              const SizedBox(height: 8),
              Text(
                'Contact: ${contact!.phone}',
                style: const TextStyle(color: _green),
              ),
            ],
            const SizedBox(height: 7),
            Text(
              _shortDate(enquiry.createdAt),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (isFarmer && enquiry.status == 'pending') ...[
              const SizedBox(height: 13),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _respond(context, false),
                      child: const Text('Decline'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _respond(context, true),
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('Accept'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _respond(BuildContext context, bool accept) async {
    try {
      await store.respondToEnquiry(enquiry.id, accept: accept);
      if (context.mounted) {
        _showMessage(
          context,
          accept
              ? 'Enquiry accepted. Remaining quantity updated.'
              : 'Enquiry declined.',
        );
      }
    } catch (error) {
      if (context.mounted) _showMessage(context, _readableError(error));
    }
  }
}

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({required this.store, super.key});

  final ConnectStore store;

  @override
  Widget build(BuildContext context) {
    final user = store.currentUser!;
    final items = store.notifications
        .where((item) => item.recipientId == user.id)
        .toList();
    return _PageList(
      children: [
        const _WelcomeBanner(
          eyebrow: 'A LITTLE UPDATE',
          title: 'Notifications',
          subtitle: 'Enquiry updates and activity on your account.',
          icon: Icons.notifications_active_outlined,
        ),
        const SizedBox(height: 16),
        if (items.isEmpty)
          const _EmptyCard(
            icon: Icons.notifications_none_rounded,
            title: 'You’re all caught up',
            body: 'New enquiry and response updates will appear here.',
          )
        else
          for (final item in items) ...[
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                leading: CircleAvatar(
                  backgroundColor: item.isRead ? _cream : _lightGreen,
                  child: Icon(
                    item.title.startsWith('New enquiry')
                        ? Icons.mark_chat_unread_outlined
                        : Icons.campaign_outlined,
                    color: _forest,
                  ),
                ),
                title: Text(
                  item.title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Text('${item.body}\n${_shortDate(item.createdAt)}'),
                ),
                isThreeLine: true,
                trailing: item.isRead
                    ? null
                    : const Icon(Icons.circle, size: 9, color: _green),
              ),
            ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}

class PickupPage extends StatelessWidget {
  const PickupPage({
    required this.store,
    required this.onEditProfile,
    super.key,
  });

  final ConnectStore store;
  final VoidCallback onEditProfile;

  @override
  Widget build(BuildContext context) {
    final user = store.currentUser!;
    final listings = store.produce.where((item) => item.farmerId == user.id);
    return _PageList(
      children: [
        _WelcomeBanner(
          eyebrow: 'A PLACE TO MEET',
          title: 'Pickup location',
          subtitle: 'Clear directions make collection easier for everyone.',
          icon: Icons.location_on_rounded,
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'YOUR LOCATION',
                  style: TextStyle(
                    color: _green,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 13),
                _DetailLine(
                  icon: Icons.holiday_village_outlined,
                  label: 'Village / town',
                  value: user.village,
                ),
                _DetailLine(
                  icon: Icons.map_outlined,
                  label: 'District',
                  value: user.district,
                ),
                _DetailLine(
                  icon: Icons.place_outlined,
                  label: 'Pickup point',
                  value: user.pickupLocation,
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: onEditProfile,
                  icon: const Icon(Icons.edit_location_alt_outlined),
                  label: const Text('Edit location'),
                ),
              ],
            ),
          ),
        ),
        if (user.role == UserRole.farmer) ...[
          const SizedBox(height: 20),
          const _SectionHeading(title: 'Your listing pickup points'),
          const SizedBox(height: 10),
          if (listings.isEmpty)
            const _EmptyCard(
              icon: Icons.location_searching,
              title: 'No listing locations yet',
              body: 'Add a listing to share its pickup point with buyers.',
            )
          else
            for (final item in listings) ...[
              Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: _lightGreen,
                    child: Icon(Icons.eco_outlined, color: _forest),
                  ),
                  title: Text(item.name),
                  subtitle: Text(
                    '${item.pickupLocation} · ${item.village}, ${item.district}',
                  ),
                  isThreeLine: true,
                ),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ],
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({required this.store, required this.onEdit, super.key});

  final ConnectStore store;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final user = store.currentUser!;
    return _PageList(
      children: [
        _WelcomeBanner(
          eyebrow: user.role == UserRole.farmer
              ? 'GROWER PROFILE'
              : 'BUYER PROFILE',
          title: user.name,
          subtitle: user.role == UserRole.farmer
              ? 'Local farmer'
              : 'Local buyer',
          icon: user.role == UserRole.farmer
              ? Icons.agriculture_rounded
              : Icons.person_rounded,
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                _DetailLine(
                  icon: Icons.email_outlined,
                  label: 'Email',
                  value: user.email,
                ),
                _DetailLine(
                  icon: Icons.phone_outlined,
                  label: 'Phone',
                  value: user.phone,
                ),
                _DetailLine(
                  icon: Icons.holiday_village_outlined,
                  label: 'Village',
                  value: user.village,
                ),
                _DetailLine(
                  icon: Icons.map_outlined,
                  label: 'District',
                  value: user.district,
                ),
                _DetailLine(
                  icon: Icons.location_on_outlined,
                  label: 'Pickup point',
                  value: user.pickupLocation,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit profile'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 15),
        _TipCard(
          icon: Icons.lock_outline_rounded,
          title: 'Your account',
          body: 'This account is stored on this device. Use Settings to sign out.',
        ),
      ],
    );
  }
}

Future<void> _showProfileForm(BuildContext context, ConnectStore store) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _ProfileForm(store: store),
  );
}

class _ProfileForm extends StatefulWidget {
  const _ProfileForm({required this.store});

  final ConnectStore store;

  @override
  State<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<_ProfileForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: widget.store.currentUser!.name,
  );
  late final _phone = TextEditingController(
    text: widget.store.currentUser!.phone,
  );
  late final _village = TextEditingController(
    text: widget.store.currentUser!.village,
  );
  late final _district = TextEditingController(
    text: widget.store.currentUser!.district,
  );
  late final _pickup = TextEditingController(
    text: widget.store.currentUser!.pickupLocation,
  );
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _village.dispose();
    _district.dispose();
    _pickup.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _form,
        child: ListView(
          shrinkWrap: true,
          children: [
            Text(
              'Edit your profile',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(color: _forest, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            _profileField(_name, 'Full name', Icons.person_outline),
            const SizedBox(height: 12),
            _profileField(
              _phone,
              'Phone number',
              Icons.phone_outlined,
              type: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _profileField(
                    _village,
                    'Village / town',
                    Icons.holiday_village,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _profileField(
                    _district,
                    'District',
                    Icons.map_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _profileField(_pickup, 'Pickup point', Icons.location_on_outlined),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: _saving
                  ? null
                  : () async {
                      if (!(_form.currentState?.validate() ?? false)) return;
                      setState(() => _saving = true);
                      try {
                        await widget.store.updateProfile(
                          name: _name.text,
                          phone: _phone.text,
                          village: _village.text,
                          district: _district.text,
                          pickupLocation: _pickup.text,
                        );
                        if (context.mounted) {
                          Navigator.pop(context);
                        }
                      } catch (error) {
                        if (context.mounted) {
                          _showMessage(context, _readableError(error));
                        }
                      } finally {
                        if (mounted) setState(() => _saving = false);
                      }
                    },
              child: Text(_saving ? 'Saving…' : 'Save profile'),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _profileField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType? type,
  }) => TextFormField(
    controller: controller,
    validator: (value) =>
        value == null || value.trim().isEmpty ? 'Required.' : null,
    keyboardType: type,
    decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
  );
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({required this.store, super.key});

  final ConnectStore store;

  @override
  Widget build(BuildContext context) => _PageList(
    children: [
      const _WelcomeBanner(
        eyebrow: 'MAKE IT YOURS',
        title: 'Settings',
        subtitle: 'Your preferences and account controls.',
        icon: Icons.settings_rounded,
      ),
      const SizedBox(height: 16),
      Card(
        child: Column(
          children: [
            SwitchListTile(
              value: store.darkMode,
              onChanged: (value) async {
                try {
                  await store.setDarkMode(value);
                } catch (error) {
                  if (context.mounted) {
                    _showMessage(context, _readableError(error));
                  }
                }
              },
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Dark appearance'),
              subtitle: const Text('Use a darker colour palette'),
            ),
            const Divider(height: 1),
            const ListTile(
              leading: Icon(Icons.storage_outlined),
              title: Text('On-device storage'),
              subtitle: Text('Your data stays on this device.'),
            ),
            const Divider(height: 1),
            const ListTile(
              leading: Icon(Icons.info_outline_rounded),
              title: Text('About CONNECT'),
              subtitle: Text(
                'Connecting small farmers to local buyers. Version 1.0.0',
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: () async {
            final confirmed = await showDialog<bool>(
              context: context,
              builder: (dialogContext) => AlertDialog(
                title: const Text('Sign out?'),
                content: const Text(
                  'Your account and listings stay saved on this device.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext, false),
                    child: const Text('Stay signed in'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(dialogContext, true),
                    child: const Text('Sign out'),
                  ),
                ],
              ),
            );
            if (confirmed != true) return;
            try {
              await store.logout();
            } catch (error) {
              if (context.mounted) {
                _showMessage(context, _readableError(error));
              }
            }
          },
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Sign out'),
        ),
      ),
      const SizedBox(height: 10),
      Text(
        'Local accounts are not synced between devices. Back up anything important before removing the app.',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ],
  );
}

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

String _readableError(Object error) {
  if (error is StateError) return error.message.toString();
  return error.toString();
}

String _money(double price) => '₹${_quantity(price)}';

String _quantity(double quantity) => quantity == quantity.roundToDouble()
    ? quantity.toInt().toString()
    : quantity.toStringAsFixed(2);

String _shortDate(DateTime value) {
  final local = value.toLocal();
  final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  final period = local.hour < 12 ? 'AM' : 'PM';
  return '${local.day}/${local.month}/${local.year} · $hour:$minute $period';
}
