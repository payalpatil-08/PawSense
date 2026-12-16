
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:paw_sense/pet_state.dart';
import 'package:paw_sense/Screen/dashboard_screen.dart' as dashboard;
import 'package:paw_sense/Screen/health_vitals_screen.dart';
import 'package:paw_sense/Screen/activity_screen.dart';
import 'package:paw_sense/Screen/live_location_screen.dart';
import 'package:paw_sense/Screen/vaccination_screen.dart';
import 'package:paw_sense/Screen/vaccination_store.dart';
import 'package:paw_sense/Screen/alerts_screen.dart';
import 'package:paw_sense/Screen/history_screen.dart';
import 'package:paw_sense/Screen/collar_control_screen.dart';
import 'package:paw_sense/Screen/settings_screen.dart';
import 'package:paw_sense/Screen/pet_profile_screen.dart';
import 'package:paw_sense/Screen/ai_chatbot_screen.dart';

class MainLayoutScreen extends StatefulWidget {
  const MainLayoutScreen({super.key});

  @override
  State<MainLayoutScreen> createState() => _MainLayoutScreenState();
}

class _MainLayoutScreenState extends State<MainLayoutScreen> {
  int _selectedIndex = 0;

  String _searchQuery = '';

  final GlobalKey<ScaffoldState> _scaffoldKey =
  GlobalKey<ScaffoldState>();

  final PetState _petState = PetState();
  final VaccinationStore _vaccinationStore = VaccinationStore();

  final TextEditingController _searchController =
  TextEditingController();

  final List<String> _monitorItems = const [
    'Dashboard',
    'Health & Vitals',
    'Activity',
    'Live Location',
    'Vaccination',
    'Alerts',
    'History',
    'Collar Control',
  ];

  final List<IconData> _monitorIcons = const [
    Icons.dashboard_outlined,
    Icons.favorite_border,
    Icons.pets_outlined,
    Icons.location_on_outlined,
    Icons.vaccines_outlined,
    Icons.notifications_none,
    Icons.history,
    Icons.sensors_outlined,
  ];

  final List<String> _accountItems = const [
    'Settings',
    'Pet Profile',
  ];

  final List<IconData> _accountIcons = const [
    Icons.settings_outlined,
    Icons.pets_outlined,
  ];

  // Screens are rebuilt with the latest search query.
  // IndexedStack preserves the state of existing screen widgets.

  List<Widget> get _screens => [
    dashboard.DashboardScreen(
      petState: _petState,
      vaccinationStore: _vaccinationStore,
      onOpenVaccinations: () {
        _openSection(4);
      },
      onOpenAIChatbot: () {
        _openSection(10);
      },
    ),
    const HealthVitalsScreen(),
    const ActivityScreen(),
    const LiveLocationScreen(),
    VaccinationScreen(
      store: _vaccinationStore,
      searchQuery: _searchQuery,
    ),
    AlertsScreen(
      store: _vaccinationStore,
    ),
    const HistoryScreen(),
    const CollarControlScreen(),
    const SettingsScreen(),
    const PetProfileScreen(),
    AIChatbotScreen(
      searchQuery: _searchQuery,
    ),
  ];

  static const Color background = Color(0xFFF7F0E6);
  static const Color sidebar = Color(0xFFFFFCF8);
  static const Color header = Color(0xFFFFFCF8);
  static const Color brown = Color(0xFF4B362C);
  static const Color brownLight = Color(0xFF8B6B55);
  static const Color green = Color(0xFF709A68);
  static const Color greenLight = Color(0xFFE8F1E4);
  static const Color border = Color(0xFFE8DCCB);
  static const Color selectedNav = Color(0xFFEAD8C1);
  static const Color searchBackground = Color(0xFFF1E8DC);

  @override
  void initState() {
    super.initState();
    _petState.loadSavedPetPhoto();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _petState.dispose();
    _vaccinationStore.dispose();
    super.dispose();
  }

  // SHARED SEARCH

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
    });
  }

  String _getSearchHint() {
    switch (_selectedIndex) {
      case 0:
        return "Search ${_petState.name}'s dashboard...";

      case 1:
        return 'Search health readings...';

      case 2:
        return 'Search activity records...';

      case 3:
        return 'Search location information...';

      case 4:
        return 'Search vaccinations, doses, vet...';

      case 5:
        return 'Search alerts...';

      case 6:
        return 'Search history records...';

      case 7:
        return 'Search collar information...';

      case 8:
        return 'Search settings...';

      case 9:
        return 'Search pet profile...';

      case 10:
        return 'Search chatbot messages...';

      default:
        return 'Search PawSense...';
    }
  }

  // NAVIGATION

  void _openSection(int index) {
    setState(() {
      _selectedIndex = index;
    });

    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      _scaffoldKey.currentState?.closeDrawer();
    }
  }

  void _openAlerts() {
    _openSection(5);
  }

  // RESPONSIVE MAIN LAYOUT

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isMobile = constraints.maxWidth < 800;

        return WillPopScope(
          onWillPop: () async {
            if (_selectedIndex != 0) {
              _openSection(0);
              return false;
            }

            return true;
          },
          child: Scaffold(
            key: _scaffoldKey,
            backgroundColor: background,

            drawer: isMobile
                ? Drawer(
              width: 250,
              backgroundColor: sidebar,
              child: SafeArea(
                child: AnimatedBuilder(
                  animation: _petState,
                  builder: (context, _) => _buildSidebar(),
                ),
              ),
            )
                : null,

            body: SafeArea(
              child: isMobile
                  ? Column(
                children: [
                  _buildMobileTopBar(),
                  Expanded(
                    child: IndexedStack(
                      index: _selectedIndex,
                      children: _screens,
                    ),
                  ),
                ],
              )
                  : Row(
                children: [
                  AnimatedBuilder(
                    animation: _petState,
                    builder: (context, _) => _buildSidebar(),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        AnimatedBuilder(
                          animation: _petState,
                          builder: (context, _) => _buildTopBar(),
                        ),
                        Expanded(
                          child: IndexedStack(
                            index: _selectedIndex,
                            children: _screens,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // MOBILE TOP BAR

  Widget _buildMobileTopBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: const BoxDecoration(
        color: header,
        border: Border(
          bottom: BorderSide(
            color: border,
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () {
                  _scaffoldKey.currentState?.openDrawer();
                },
                icon: const Icon(
                  Icons.menu,
                  color: brown,
                  size: 27,
                ),
                tooltip: 'Open navigation menu',
              ),
              const SizedBox(width: 5),
              Text(
                'PawSense',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: brown,
                ),
              ),
              const Spacer(),

              // Actual connection status is not available yet.
              const Icon(
                Icons.bluetooth_disabled,
                color: Color(0xFF9A8E83),
                size: 20,
              ),
              const SizedBox(width: 5),

              IconButton(
                onPressed: _openAlerts,
                tooltip: 'Open alerts',
                icon: const Icon(
                  Icons.notifications_none,
                  color: brown,
                  size: 25,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildSearchField(),
        ],
      ),
    );
  }

  // SHARED SEARCH FIELD

  Widget _buildSearchField() {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: searchBackground,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: const Color(0xFFE9DCCB),
        ),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _onSearchChanged,
        style: const TextStyle(
          color: brown,
          fontSize: 13,
        ),
        cursorColor: brownLight,
        decoration: InputDecoration(
          hintText: _getSearchHint(),
          hintStyle: const TextStyle(
            color: Color(0xFF96908A),
            fontSize: 12,
          ),
          prefixIcon: const Icon(
            Icons.search,
            color: Color(0xFF8C8177),
            size: 20,
          ),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: _searchController,
            builder: (context, value, child) {
              if (value.text.isEmpty) {
                return const SizedBox.shrink();
              }

              return IconButton(
                tooltip: 'Clear search',
                onPressed: () {
                  _searchController.clear();
                  _onSearchChanged('');
                },
                icon: const Icon(
                  Icons.close,
                  size: 18,
                  color: brownLight,
                ),
              );
            },
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 11,
          ),
        ),
      ),
    );
  }

  // DESKTOP SIDEBAR

  Widget _buildSidebar() {
    return Container(
      width: 250,
      decoration: const BoxDecoration(
        color: sidebar,
        border: Border(
          right: BorderSide(
            color: border,
            width: 1,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 62,
                  height: 62,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3E6D5),
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Image.asset(
                    'assets/paw.png',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.pets,
                        color: Color(0xFFB9824D),
                        size: 32,
                      );
                    },
                  ),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PawSense',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: brown,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Smart Pet Care',
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF9A8D82),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 30),
            _buildPetCard(),
            const SizedBox(height: 28),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle('MONITOR'),
                    const SizedBox(height: 7),
                    for (int i = 0; i < _monitorItems.length; i++)
                      _navItem(
                        title: _monitorItems[i],
                        icon: _monitorIcons[i],
                        index: i,
                      ),
                    const SizedBox(height: 18),
                    _sectionTitle('ACCOUNT'),
                    const SizedBox(height: 7),
                    for (int i = 0; i < _accountItems.length; i++)
                      _navItem(
                        title: _accountItems[i],
                        icon: _accountIcons[i],
                        index: i + 8,
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            _buildAIHealthGuard(),
          ],
        ),
      ),
    );
  }

  // PET CARD

  Widget _buildPetCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF1E5D5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE9D8C3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 67,
            height: 67,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: const Color(0xFFD7A875),
              borderRadius: BorderRadius.circular(16),
            ),
            child: _petState.imageBytes != null
                ? Image.memory(
              _petState.imageBytes!,
              fit: BoxFit.cover,
            )
                : const Center(
              child: Text(
                '🐶',
                style: TextStyle(fontSize: 34),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _petState.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: brown,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _petState.breed,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: brownLight,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // AI HEALTH GUARD

  Widget _buildAIHealthGuard() {
    return InkWell(
      onTap: () {
        _openSection(10);
      },
      borderRadius: BorderRadius.circular(15),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: greenLight,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Color(0xFFD5E8D1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.auto_awesome,
                color: green,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AI Health Guard',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF3D7540),
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Pet care assistant',
                    style: TextStyle(
                      fontSize: 10,
                      color: Color(0xFF759477),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // SECTION TITLE

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 7),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
          color: Color(0xFF9A8E83),
        ),
      ),
    );
  }

  // NAVIGATION ITEMS

  Widget _navItem({
    required String title,
    required IconData icon,
    required int index,
  }) {
    final bool selected = _selectedIndex == index;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: InkWell(
        onTap: () {
          _openSection(index);
        },
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: selected ? selectedNav : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: selected
                ? const Border(
              left: BorderSide(
                color: Color(0xFFB9824D),
                width: 3,
              ),
            )
                : null,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 21,
                color: selected
                    ? brown
                    : const Color(0xFF81766D),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: selected
                      ? brown
                      : const Color(0xFF514A46),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // DESKTOP TOP BAR

  Widget _buildTopBar() {
    return Container(
      height: 74,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      decoration: const BoxDecoration(
        color: header,
        border: Border(
          bottom: BorderSide(
            color: border,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: _buildSearchField(),
              ),
            ),
          ),
          const SizedBox(width: 20),

          // Actual collar connection has not been implemented yet.
          const Row(
            children: [
              Icon(
                Icons.bluetooth_disabled,
                size: 21,
                color: Color(0xFF9A8E83),
              ),
              SizedBox(width: 8),
              Text(
                'Collar status unavailable',
                style: TextStyle(
                  fontSize: 13,
                  color: brownLight,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(width: 25),

          // Alerts navigation button
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: header,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: border),
            ),
            child: IconButton(
              onPressed: _openAlerts,
              tooltip: 'Open alerts',
              icon: const Icon(
                Icons.notifications_none,
                size: 25,
                color: brown,
              ),
            ),
          ),
          const SizedBox(width: 18),
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: Color(0xFFC69A6B),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text(
                'PP',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Payal Patil',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: brown,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Pet Parent',
                style: TextStyle(
                  fontSize: 10,
                  color: brownLight,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
