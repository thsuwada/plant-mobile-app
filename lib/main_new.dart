import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => PlantProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Plant Mobile App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        useMaterial3: true,
      ),
      home: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          if (auth.isLoggedIn) {
            return auth.isAdmin ? const AdminDashboard() : const UserDashboard();
          }
          return const LoginScreen();
        },
      ),
    );
  }
}

// Models
class Plant {
  final String id;
  final String name;
  final String species;
  final String wateringFrequency;
  final String lightRequirement;
  final String imageUrl;

  Plant({
    required this.id,
    required this.name,
    required this.species,
    required this.wateringFrequency,
    required this.lightRequirement,
    required this.imageUrl,
  });
}

// Providers
class AuthProvider extends ChangeNotifier {
  String _email = '';
  String _password = '';
  bool _isLoggedIn = false;
  bool _isAdmin = false;

  String get email => _email;
  String get password => _password;
  bool get isLoggedIn => _isLoggedIn;
  bool get isAdmin => _isAdmin;

  Future<void> login(String email, String password) async {
    // Mock authentication
    if (email == 'admin@example.com' && password == '123456') {
      _email = email;
      _password = password;
      _isLoggedIn = true;
      _isAdmin = true;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('email', email);
      await prefs.setBool('isAdmin', true);

      notifyListeners();
    } else if (email.contains('@') && password.isNotEmpty) {
      // Regular user
      _email = email;
      _password = password;
      _isLoggedIn = true;
      _isAdmin = false;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('email', email);
      await prefs.setBool('isAdmin', false);

      notifyListeners();
    }
  }

  Future<void> logout() async {
    _email = '';
    _password = '';
    _isLoggedIn = false;
    _isAdmin = false;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('email');
    await prefs.remove('isAdmin');

    notifyListeners();
  }
}

class PlantProvider extends ChangeNotifier {
  List<Plant> _plants = [
    Plant(
      id: '1',
      name: 'Monstera Deliciosa',
      species: 'Monstera deliciosa',
      wateringFrequency: '7 days',
      lightRequirement: 'Bright indirect light',
      imageUrl: '🪴',
    ),
    Plant(
      id: '2',
      name: 'Snake Plant',
      species: 'Sansevieria trifasciata',
      wateringFrequency: '14 days',
      lightRequirement: 'Low to bright light',
      imageUrl: '🌿',
    ),
    Plant(
      id: '3',
      name: 'Pothos',
      species: 'Epipremnum aureum',
      wateringFrequency: '5 days',
      lightRequirement: 'Medium indirect light',
      imageUrl: '🌱',
    ),
  ];

  List<Plant> get plants => _plants;

  void addPlant(Plant plant) {
    _plants.add(Plant(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: plant.name,
      species: plant.species,
      wateringFrequency: plant.wateringFrequency,
      lightRequirement: plant.lightRequirement,
      imageUrl: plant.imageUrl,
    ));
    notifyListeners();
  }

  void updatePlant(String id, Plant updatedPlant) {
    final index = _plants.indexWhere((p) => p.id == id);
    if (index != -1) {
      _plants[index] = Plant(
        id: id,
        name: updatedPlant.name,
        species: updatedPlant.species,
        wateringFrequency: updatedPlant.wateringFrequency,
        lightRequirement: updatedPlant.lightRequirement,
        imageUrl: updatedPlant.imageUrl,
      );
      notifyListeners();
    }
  }

  void deletePlant(String id) {
    _plants.removeWhere((p) => p.id == id);
    notifyListeners();
  }
}

// Screens
class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late TextEditingController _emailController;
  late TextEditingController _passwordController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Plant Mobile App')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '🌱 Plant Manager',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 32),
            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: 'Email',
                hintText: 'admin@example.com',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Password',
                hintText: '123456',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                context.read<AuthProvider>().login(
                      _emailController.text,
                      _passwordController.text,
                    );
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
              child: const Text('Login'),
            ),
            const SizedBox(height: 16),
            Text(
              'Demo: admin@example.com / 123456 (Admin)',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({Key? key}) : super(key: key);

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
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
        ],
      ),
      body: Consumer<PlantProvider>(
        builder: (context, plantProvider, _) {
          return ListView.builder(
            itemCount: plantProvider.plants.length,
            itemBuilder: (context, index) {
              final plant = plantProvider.plants[index];
              return PlantCard(
                plant: plant,
                isAdmin: true,
                onEdit: () => _showPlantDialog(context, plant),
                onDelete: () => plantProvider.deletePlant(plant.id),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showPlantDialog(context, null),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showPlantDialog(BuildContext context, Plant? plant) {
    showDialog(
      context: context,
      builder: (context) => PlantFormDialog(plant: plant),
    );
  }
}

class UserDashboard extends StatelessWidget {
  const UserDashboard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Plant Collection'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
        ],
      ),
      body: Consumer<PlantProvider>(
        builder: (context, plantProvider, _) {
          return ListView.builder(
            itemCount: plantProvider.plants.length,
            itemBuilder: (context, index) {
              final plant = plantProvider.plants[index];
              return PlantCard(plant: plant, isAdmin: false);
            },
          );
        },
      ),
    );
  }
}

class PlantCard extends StatelessWidget {
  final Plant plant;
  final bool isAdmin;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const PlantCard({
    Key? key,
    required this.plant,
    required this.isAdmin,
    this.onEdit,
    this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${plant.imageUrl} ${plant.name}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Species: ${plant.species}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                if (isAdmin)
                  PopupMenuButton(
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        child: const Text('Edit'),
                        onTap: onEdit,
                      ),
                      PopupMenuItem(
                        child: const Text('Delete'),
                        onTap: onDelete,
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Watering: ${plant.wateringFrequency}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Light: ${plant.lightRequirement}',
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
}

class PlantFormDialog extends StatefulWidget {
  final Plant? plant;

  const PlantFormDialog({Key? key, this.plant}) : super(key: key);

  @override
  State<PlantFormDialog> createState() => _PlantFormDialogState();
}

class _PlantFormDialogState extends State<PlantFormDialog> {
  late TextEditingController _nameController;
  late TextEditingController _speciesController;
  late TextEditingController _wateringController;
  late TextEditingController _lightController;

  String _selectedEmoji = '🪴';
  final List<String> _emojis = ['🪴', '🌿', '🌱', '🌳', '🍃', '🌾'];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.plant?.name ?? '');
    _speciesController =
        TextEditingController(text: widget.plant?.species ?? '');
    _wateringController =
        TextEditingController(text: widget.plant?.wateringFrequency ?? '');
    _lightController =
        TextEditingController(text: widget.plant?.lightRequirement ?? '');
    _selectedEmoji = widget.plant?.imageUrl ?? '🪴';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _speciesController.dispose();
    _wateringController.dispose();
    _lightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.plant == null ? 'Add Plant' : 'Edit Plant'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              spacing: 8,
              children: _emojis
                  .map(
                    (emoji) => GestureDetector(
                      onTap: () => setState(() => _selectedEmoji = emoji),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: _selectedEmoji == emoji
                                ? Colors.green
                                : Colors.grey,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(emoji, style: const TextStyle(fontSize: 32)),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Plant Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _speciesController,
              decoration: const InputDecoration(
                labelText: 'Species',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _wateringController,
              decoration: const InputDecoration(
                labelText: 'Watering Frequency',
                hintText: 'e.g., 7 days',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _lightController,
              decoration: const InputDecoration(
                labelText: 'Light Requirement',
                hintText: 'e.g., Bright indirect light',
                border: OutlineInputBorder(),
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
        ElevatedButton(
          onPressed: () {
            final plant = Plant(
              id: widget.plant?.id ?? '',
              name: _nameController.text,
              species: _speciesController.text,
              wateringFrequency: _wateringController.text,
              lightRequirement: _lightController.text,
              imageUrl: _selectedEmoji,
            );

            if (widget.plant == null) {
              context.read<PlantProvider>().addPlant(plant);
            } else {
              context.read<PlantProvider>().updatePlant(widget.plant!.id, plant);
            }

            Navigator.pop(context);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
