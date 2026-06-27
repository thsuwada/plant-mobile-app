import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'config/api_config.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => PlantProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => RequestProvider()),
      ],
      child: MaterialApp(
        title: 'Plant Care App',
        theme: ThemeData(
          primarySwatch: Colors.green,
          useMaterial3: true,
        ),
        home: Consumer<AuthProvider>(
          builder: (context, authProvider, _) {
            if (authProvider.isAuthenticated) {
              return authProvider.isAdmin ? AdminDashboard() : UserDashboard();
            }
            return const LoginScreen();
          },
        ),
      ),
    );
  }
}

// Models
class Plant {
  final String id;
  final String name;
  final String imageUrl;
  final String careInstructions;
  final double latitude;
  final double longitude;
  final List<Review> reviews;

  Plant({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.careInstructions,
    required this.latitude,
    required this.longitude,
    this.reviews = const [],
  });
}

class Review {
  final String id;
  final String userName;
  final String text;
  final int rating;

  Review({
    required this.id,
    required this.userName,
    required this.text,
    required this.rating,
  });
}

class PlantRequest {
  final String id;
  final String plantName;
  final String description;
  final String status;
  final DateTime requestDate;

  PlantRequest({
    required this.id,
    required this.plantName,
    required this.description,
    required this.status,
    required this.requestDate,
  });
}

class User {
  final String id;
  final String name;
  final String email;
  final String profileImage;
  final String bio;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.profileImage,
    required this.bio,
  });
}

// Providers
class AuthProvider extends ChangeNotifier {
  bool _isAuthenticated = false;
  bool _isAdmin = false;
  String _currentUser = '';
  int _userId = 0;

  bool get isAuthenticated => _isAuthenticated;
  bool get isAdmin => _isAdmin;
  String get currentUser => _currentUser;
  int get userId => _userId;

  Future<bool> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.authLogin),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final user = data['user'] ?? data;
        _isAuthenticated = true;
        _isAdmin = user['is_admin'] == 1 ||
            user['is_admin'] == true ||
            user['isAdmin'] == 1 ||
            user['isAdmin'] == true;
        _currentUser = user['email'] ?? data['email'] ?? email;
        _userId = user['id'] ?? data['id'] ?? 0;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      print('Login error: $e');
      return false;
    }
  }

  Future<bool> register(String email, String password, String name) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.authRegister),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
          'name': name,
        }),
      );

      if (response.statusCode == 201) {
        return await login(email, password);
      }
      return false;
    } catch (e) {
      print('Register error: $e');
      return false;
    }
  }

  void logout() {
    _isAuthenticated = false;
    _isAdmin = false;
    _currentUser = '';
    _userId = 0;
    notifyListeners();
  }
}

class PlantProvider extends ChangeNotifier {
  List<Plant> _plants = [];
  bool _loading = true;
  String _error = '';

  List<Plant> get plants => _plants;
  bool get loading => _loading;
  String get error => _error;

  PlantProvider() {
    loadPlants();
  }

  Future<void> loadPlants() async {
    _loading = true;
    _error = '';
    try {
      final response = await http.get(Uri.parse(ApiConfig.plants));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        _plants = data.map((plant) {
          return Plant(
            id: plant['id'].toString(),
            name: plant['name'] ?? 'Unknown',
            imageUrl: plant['image_url'] ?? '',
            careInstructions: plant['description'] ?? '',
            latitude: (plant['latitude'] ?? 0.0).toDouble(),
            longitude: (plant['longitude'] ?? 0.0).toDouble(),
            reviews: [],
          );
        }).toList();
      } else {
        _error = 'Failed to load plants';
      }
    } catch (e) {
      _error = e.toString();
      // Fallback to sample data
      _plants = [
        Plant(
          id: '1',
          name: 'Rose',
          imageUrl: '',
          careInstructions: 'Beautiful flowering plant',
          latitude: 37.7749,
          longitude: -122.4194,
          reviews: [],
        ),
        Plant(
          id: '2',
          name: 'Tulip',
          imageUrl: '',
          careInstructions: 'Spring-blooming flower',
          latitude: 37.7749,
          longitude: -122.4294,
          reviews: [],
        ),
        Plant(
          id: '3',
          name: 'Sunflower',
          imageUrl: '',
          careInstructions: 'Large yellow flower',
          latitude: 37.7849,
          longitude: -122.4194,
          reviews: [],
        ),
      ];
    }
    _loading = false;
    notifyListeners();
  }

  Plant getPlantById(String id) {
    try {
      return _plants.firstWhere((plant) => plant.id == id);
    } catch (e) {
      return Plant(
        id: '0',
        name: 'Unknown',
        imageUrl: '',
        careInstructions: 'Plant not found',
        latitude: 0.0,
        longitude: 0.0,
        reviews: [],
      );
    }
  }

  void addReview(String plantId, Review review) {
    try {
      final plant = getPlantById(plantId);
      if (plant.id != '0') {
        plant.reviews.add(review);
        notifyListeners();
      }
    } catch (e) {
      print('Error adding review: $e');
    }
  }
}

class UserProvider extends ChangeNotifier {
  late User _currentUser;

  UserProvider() {
    _currentUser = User(
      id: '1',
      name: 'John Doe',
      email: 'john@example.com',
      profileImage: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=500',
      bio: 'Plant lover and gardening enthusiast',
    );
  }

  User get currentUser => _currentUser;
}

class RequestProvider extends ChangeNotifier {
  List<PlantRequest> _requests = [];
  bool _loading = false;

  List<PlantRequest> get requests => _requests;

  RequestProvider() {
    loadRequests();
  }

  Future<void> loadRequests() async {
    _loading = true;
    try {
      final response = await http.get(Uri.parse(ApiConfig.requests));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        _requests = data.map((req) {
          return PlantRequest(
            id: req['id'].toString(),
            plantName: req['plant_name'] ?? 'Unknown',
            description: req['description'] ?? '',
            status: req['status'] ?? 'pending',
            requestDate: DateTime.parse(req['request_date'] ?? DateTime.now().toString()),
          );
        }).toList();
      }
    } catch (e) {
      print('Error loading requests: $e');
      // Fallback to sample data
      _requests = [
        PlantRequest(
          id: '1',
          plantName: 'Fiddle Leaf Fig',
          description: 'Looking for care tips',
          status: 'pending',
          requestDate: DateTime.now().subtract(Duration(days: 2)),
        ),
        PlantRequest(
          id: '2',
          plantName: 'Orchid',
          description: 'Plant is wilting',
          status: 'approved',
          requestDate: DateTime.now().subtract(Duration(days: 5)),
        ),
      ];
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> addRequest(PlantRequest request, {int userId = 1}) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.requests),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'plantName': request.plantName,
          'description': request.description,
          'status': request.status.toLowerCase(),
          'userId': userId,
        }),
      );

      if (response.statusCode == 201) {
        _requests.add(request);
        notifyListeners();
      }
    } catch (e) {
      print('Error adding request: $e');
      _requests.add(request);
      notifyListeners();
    }
  }
}

// Screens
class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool isAdmin = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[50],
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.eco, size: 80, color: Colors.green[700]),
                const SizedBox(height: 24),
                Text(
                  'Plant Care App',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.green[700],
                      ),
                ),
                const SizedBox(height: 48),
                TextField(
                  controller: emailController,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    prefixIcon: const Icon(Icons.email),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                CheckboxListTile(
                  title: const Text('Login as Admin'),
                  value: isAdmin,
                  onChanged: (value) {
                    setState(() {
                      isAdmin = value ?? false;
                    });
                  },
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    context.read<AuthProvider>().login(
                          emailController.text,
                          passwordController.text,
                        );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[700],
                    padding: const EdgeInsets.symmetric(
                      horizontal: 48,
                      vertical: 16,
                    ),
                  ),
                  child: const Text('Login', style: TextStyle(fontSize: 16)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AdminDashboard extends StatefulWidget {
  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthProvider>().logout();
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              title: const Text('Manage Plants'),
              leading: const Icon(Icons.local_florist),
              onTap: () {},
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('View Requests'),
              leading: const Icon(Icons.assignment),
              onTap: () {},
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('User Management'),
              leading: const Icon(Icons.people),
              onTap: () {},
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Analytics'),
              leading: const Icon(Icons.analytics),
              onTap: () {},
            ),
          ),
        ],
      ),
    );
  }
}

class UserDashboard extends StatefulWidget {
  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    LandingMapScreen(),
    HomeScreen(),
    RequestsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Plant Care App'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthProvider>().logout();
            },
          ),
        ],
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Map'),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.request_page), label: 'Requests'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}

class LandingMapScreen extends StatefulWidget {
  @override
  State<LandingMapScreen> createState() => _LandingMapScreenState();
}

class _LandingMapScreenState extends State<LandingMapScreen> {
  int _currentPlantIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Consumer<PlantProvider>(
      builder: (context, plantProvider, _) {
        final plants = plantProvider.plants;
        final currentPlant = plants[_currentPlantIndex];
        final userProvider = context.read<UserProvider>();

        return Stack(
          children: [
            // Map Background - Simulated Map View (no API key issues)
            Container(
              color: const Color(0xFF90CAF9),
              child: Stack(
                children: [
                  // Grid pattern to simulate map
                  for (int i = 0; i < 8; i++)
                    Positioned(
                      left: i * 80.0,
                      top: 0,
                      bottom: 0,
                      child: Container(
                        width: 1,
                        color: Colors.white.withOpacity(0.2),
                      ),
                    ),
                  for (int i = 0; i < 8; i++)
                    Positioned(
                      top: i * 80.0,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 1,
                        color: Colors.white.withOpacity(0.2),
                      ),
                    ),
                  // Plant location markers
                  ...plants.asMap().entries.map((entry) {
                    final plant = entry.value;
                    final index = entry.key;
                    final isSelected = index == _currentPlantIndex;
                    
                    return Positioned(
                      left: 60.0 + (index * 100),
                      top: 100.0 + (index * 80),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _currentPlantIndex = index;
                          });
                        },
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isSelected ? Colors.green : Colors.red,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.location_on,
                                color: Colors.white,
                                size: isSelected ? 24 : 20,
                              ),
                            ),
                            if (isSelected)
                              Container(
                                margin: const EdgeInsets.only(top: 8),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(4),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.2),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                                child: Text(
                                  plant.name,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),

            // Search bar at top
            Positioned(
              top: 12,
              left: 16,
              right: 16,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  children: [
                    const Icon(Icons.search, color: Colors.grey, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Search plants...',
                          border: InputBorder.none,
                          hintStyle: TextStyle(color: Colors.grey[500]),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.grey[300],
                      child: ClipOval(
                        child: Container(
                          color: Colors.grey[300],
                          child: Center(
                            child: Text(
                              userProvider.currentUser.name[0].toUpperCase(),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Plant card at bottom
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 16,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Plant image
                    ClipRRect(
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(20)),
                      child: Container(
                        color: Colors.grey[200],
                        height: 140,
                        width: double.infinity,
                        child: currentPlant.imageUrl.isNotEmpty
                            ? Image.network(
                                currentPlant.imageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Center(
                                    child: Icon(
                                      Icons.local_florist,
                                      size: 80,
                                      color: Colors.green[600],
                                    ),
                                  );
                                },
                                loadingBuilder: (context, child, loadingProgress) {
                                  if (loadingProgress == null) return child;
                                  return Center(
                                    child: CircularProgressIndicator(
                                      value: loadingProgress.expectedTotalBytes != null
                                          ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                          : null,
                                    ),
                                  );
                                },
                              )
                            : Center(
                                child: Icon(
                                  Icons.local_florist,
                                  size: 80,
                                  color: Colors.green[600],
                                ),
                              ),
                      ),
                    ),

                    // Plant name and controls
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            currentPlant.name,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Latitude: ${currentPlant.latitude.toStringAsFixed(4)}, Longitude: ${currentPlant.longitude.toStringAsFixed(4)}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    _currentPlantIndex = (_currentPlantIndex -
                                            1 +
                                        plants.length) %
                                        plants.length;
                                  });
                                },
                                icon: const Icon(Icons.arrow_back),
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.green[50],
                                ),
                              ),
                              Text(
                                '${_currentPlantIndex + 1}/${plants.length}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    _currentPlantIndex =
                                        (_currentPlantIndex + 1) %
                                            plants.length;
                                  });
                                },
                                icon: const Icon(Icons.arrow_forward),
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.green[50],
                                ),
                              ),
                              ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          PlantDetailScreen(
                                              plantId: currentPlant.id),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.info_outline),
                                label: const Text('Details'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<PlantProvider>(
      builder: (context, plantProvider, _) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: plantProvider.plants
              .map(
                (plant) => Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: plant.imageUrl.isNotEmpty
                          ? Image.network(
                              plant.imageUrl,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: 60,
                                  height: 60,
                                  color: Colors.grey[300],
                                  child: Icon(Icons.local_florist, color: Colors.green[600]),
                                );
                              },
                            )
                          : Container(
                              width: 60,
                              height: 60,
                              color: Colors.grey[300],
                              child: Icon(Icons.local_florist, color: Colors.green[600]),
                            ),
                    ),
                    title: Text(plant.name),
                    subtitle: Text(plant.careInstructions),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              PlantDetailScreen(plantId: plant.id),
                        ),
                      );
                    },
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class PlantDetailScreen extends StatefulWidget {
  final String plantId;

  const PlantDetailScreen({Key? key, required this.plantId}) : super(key: key);

  @override
  State<PlantDetailScreen> createState() => _PlantDetailScreenState();
}

class _PlantDetailScreenState extends State<PlantDetailScreen> {
  final reviewController = TextEditingController();
  int rating = 5;

  @override
  Widget build(BuildContext context) {
    return Consumer<PlantProvider>(
      builder: (context, plantProvider, _) {
        final plant = plantProvider.getPlantById(widget.plantId);

        return Scaffold(
          appBar: AppBar(title: Text(plant.name)),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: plant.imageUrl.isNotEmpty
                      ? Image.network(
                          plant.imageUrl,
                          height: 300,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              height: 300,
                              width: double.infinity,
                              color: Colors.grey[200],
                              child: Center(
                                child: Icon(
                                  Icons.local_florist,
                                  size: 100,
                                  color: Colors.green[600],
                                ),
                              ),
                            );
                          },
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              height: 300,
                              width: double.infinity,
                              color: Colors.grey[200],
                              child: Center(
                                child: CircularProgressIndicator(
                                  value: loadingProgress.expectedTotalBytes != null
                                      ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                      : null,
                                ),
                              ),
                            );
                          },
                        )
                      : Container(
                          height: 300,
                          width: double.infinity,
                          color: Colors.grey[200],
                          child: Center(
                            child: Icon(
                              Icons.local_florist,
                              size: 100,
                              color: Colors.green[600],
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: 24),
                Text(
                  plant.name,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Care Instructions',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(plant.careInstructions),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Reviews',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                ...plant.reviews
                    .map(
                      (review) => Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    review.userName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                  Row(
                                    children: List.generate(
                                      5,
                                      (index) => Icon(
                                        Icons.star,
                                        color: index < review.rating
                                            ? Colors.amber
                                            : Colors.grey,
                                        size: 16,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(review.text),
                            ],
                          ),
                        ),
                      ),
                    )
                    .toList(),
                const SizedBox(height: 24),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Add Review',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Rating:'),
                            Row(
                              children: List.generate(
                                5,
                                (index) => IconButton(
                                  icon: Icon(Icons.star),
                                  onPressed: () {
                                    setState(() {
                                      rating = index + 1;
                                    });
                                  },
                                  color: index < rating
                                      ? Colors.amber
                                      : Colors.grey,
                                ),
                              ),
                            ),
                          ],
                        ),
                        TextField(
                          controller: reviewController,
                          decoration: const InputDecoration(
                            hintText: 'Write your review...',
                            border: OutlineInputBorder(),
                          ),
                          maxLines: 3,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () {
                            context.read<PlantProvider>().addReview(
                              widget.plantId,
                              Review(
                                id: DateTime.now().toString(),
                                userName: 'User',
                                text: reviewController.text,
                                rating: rating,
                              ),
                            );
                            reviewController.clear();
                            setState(() {
                              rating = 5;
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Review added successfully')),
                            );
                          },
                          child: const Text('Submit Review'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class RequestsScreen extends StatefulWidget {
  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  final plantNameController = TextEditingController();
  final descriptionController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Consumer<RequestProvider>(
      builder: (context, requestProvider, _) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'New Plant Request',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: plantNameController,
                      decoration: const InputDecoration(
                        labelText: 'Plant Name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        if (plantNameController.text.isNotEmpty &&
                            descriptionController.text.isNotEmpty) {
                          context.read<RequestProvider>().addRequest(
                            PlantRequest(
                              id: DateTime.now().toString(),
                              plantName: plantNameController.text,
                              description: descriptionController.text,
                              status: 'pending',
                              requestDate: DateTime.now(),
                            ),
                            userId: context.read<AuthProvider>().userId,
                          );
                          plantNameController.clear();
                          descriptionController.clear();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Request submitted successfully')),
                          );
                        }
                      },
                      child: const Text('Submit Request'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'My Requests',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            ...requestProvider.requests
                .map(
                  (request) => Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      title: Text(request.plantName),
                      subtitle: Text(request.description),
                      trailing: Chip(
                        label: Text(request.status),
                        backgroundColor: request.status == 'Pending'
                            ? Colors.orange
                            : Colors.green,
                      ),
                    ),
                  ),
                )
                .toList(),
          ],
        );
      },
    );
  }
}

class ProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, _) {
        final user = userProvider.currentUser;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    CircleAvatar(
                      backgroundImage: NetworkImage(user.profileImage),
                      radius: 50,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user.name,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(user.email),
                    const SizedBox(height: 16),
                    Text(
                      user.bio,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Card(
              child: ListTile(
                title: const Text('Settings'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
            ),
            Card(
              child: ListTile(
                title: const Text('Privacy Policy'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
            ),
            Card(
              child: ListTile(
                title: const Text('About'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
            ),
          ],
        );
      },
    );
  }
}
