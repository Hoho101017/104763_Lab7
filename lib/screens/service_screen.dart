
import 'package:flutter/material.dart';

import '../services/supabase_service.dart';

class ServiceScreen extends StatefulWidget {
  const ServiceScreen({super.key});

  @override
  State<ServiceScreen> createState() => _ServiceScreenState();
}

class _ServiceScreenState extends State<ServiceScreen> {

  // Supabase service
  final _supabaseService = SupabaseService();

  // Store services retrieved from Supabase
  List<Map<String, dynamic>> _services = [];

  // Loading state
  bool _isLoading = true;

  // Error message
  String? _errorMessage;


  // ==========================================
  // INITIALIZE PAGE
  // ==========================================

  @override
  void initState() {
    super.initState();
    _loadServices();
  }


  // ==========================================
  // READ: GET SERVICES FROM SUPABASE
  // ==========================================

  Future<void> _loadServices() async {

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await _supabaseService.getServices();

      if (!mounted) return;

      setState(() {
        _services = data;
      });

    } catch (error) {

      if (!mounted) return;

      setState(() {
        _errorMessage = error.toString();
      });

    } finally {

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }


  // ==========================================
  // GET ICON
  // ==========================================

  IconData _getServiceIcon(String? iconName) {

    switch (iconName) {
      case 'cleaning_services':
        return Icons.cleaning_services;

      case 'plumbing':
        return Icons.plumbing;

      case 'electrical_services':
        return Icons.electrical_services;

      case 'home_repair_service':
        return Icons.home_repair_service;

      case 'build':
      default:
        return Icons.build;
    }
  }


  // ==========================================
  // CREATE / UPDATE: SHOW SERVICE FORM
  // ==========================================

  Future<void> _showServiceDialog({
    Map<String, dynamic>? service,
  }) async {

    final bool isEditing = service != null;

    final formKey = GlobalKey<FormState>();

    final titleController = TextEditingController(
      text: service?['title']?.toString() ?? '',
    );

    final descriptionController = TextEditingController(
      text: service?['description']?.toString() ?? '',
    );

    const availableIcons = [
      'build',
      'cleaning_services',
      'plumbing',
      'electrical_services',
      'home_repair_service',
    ];

    final savedIcon = service?['icon']?.toString() ?? 'build';

    String selectedIcon =
    availableIcons.contains(savedIcon) ? savedIcon : 'build';

    // Show dialog
    final result = await showDialog<Map<String, String>>(
      context: context,

      builder: (dialogContext) {

        return AlertDialog(
          title: Text(
            isEditing ? 'Edit Service' : 'Add New Service',
          ),

          content: Form(
            key: formKey,

            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  // Service title
                  TextFormField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Service Title',
                      prefixIcon: Icon(Icons.title),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter service title';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 15),

                  // Service description
                  TextFormField(
                    controller: descriptionController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      prefixIcon: Icon(Icons.description),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter description';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 15),

                  // Service icon
                  DropdownButtonFormField<String>(
                    value: selectedIcon,

                    decoration: const InputDecoration(
                      labelText: 'Service Icon',
                      prefixIcon: Icon(Icons.image),
                      border: OutlineInputBorder(),
                    ),

                    items: const [
                      DropdownMenuItem(
                        value: 'build',
                        child: Text('Tools'),
                      ),
                      DropdownMenuItem(
                        value: 'cleaning_services',
                        child: Text('Cleaning'),
                      ),
                      DropdownMenuItem(
                        value: 'plumbing',
                        child: Text('Plumbing'),
                      ),
                      DropdownMenuItem(
                        value: 'electrical_services',
                        child: Text('Electrical'),
                      ),
                      DropdownMenuItem(
                        value: 'home_repair_service',
                        child: Text('Home Repair'),
                      ),
                    ],

                    onChanged: (value) {
                      if (value != null) {
                        selectedIcon = value;
                      }
                    },
                  ),
                ],
              ),
            ),
          ),

          actions: [

            // Cancel button
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),

            // Save button
            ElevatedButton(
              onPressed: () {

                if (formKey.currentState!.validate()) {

                  Navigator.pop(dialogContext, {
                    'title': titleController.text.trim(),
                    'description': descriptionController.text.trim(),
                    'icon': selectedIcon,
                  });
                }
              },

              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    // Dispose controllers
    titleController.dispose();
    descriptionController.dispose();

    // Return if cancelled
    if (!mounted || result == null) return;

    // Save data
    await _saveService(
      result,
      id: service?['id']?.toString(),
    );
  }


  // ==========================================
  // CREATE / UPDATE: SAVE SERVICE
  // ==========================================

  Future<void> _saveService(
      Map<String, String> data, {
        String? id,
      }) async {

    setState(() {
      _isLoading = true;
    });

    try {

      if (id == null) {

        // CREATE
        await _supabaseService.addService(
          title: data['title']!,
          description: data['description']!,
          icon: data['icon']!,
        );

      } else {

        // UPDATE
        await _supabaseService.updateService(
          id: id,
          title: data['title']!,
          description: data['description']!,
          icon: data['icon']!,
        );
      }

      // Refresh list
      await _loadServices();

      if (!mounted) return;

      _showMessage(
        id == null
            ? 'Service added successfully!'
            : 'Service updated successfully!',
        Colors.green,
      );

    } catch (error) {

      if (!mounted) return;

      _showMessage(
        'Failed to save service: $error',
        Colors.red,
      );

    } finally {

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }


  // ==========================================
  // UPDATE: EDIT SERVICE
  // ==========================================

  Future<void> _editService(
      Map<String, dynamic> service,
      ) async {

    await _showServiceDialog(
      service: service,
    );
  }


  // ==========================================
  // DELETE: CONFIRM DELETION
  // ==========================================

  Future<void> _confirmDelete(
      Map<String, dynamic> service,
      ) async {

    final confirmed = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {

        return AlertDialog(
          title: const Text('Delete Service?'),

          content: Text(
            'Are you sure you want to delete '
                '"${service['title']}"?',
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),

              onPressed: () {
                Navigator.pop(dialogContext, true);
              },

              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    await _deleteService(
      service['id'].toString(),
    );
  }


  // ==========================================
  // DELETE: DELETE SERVICE FROM SUPABASE
  // ==========================================

  Future<void> _deleteService(String id) async {

    setState(() {
      _isLoading = true;
    });

    try {

      await _supabaseService.deleteService(
        id: id,
      );

      await _loadServices();

      if (!mounted) return;

      _showMessage(
        'Service deleted successfully!',
        Colors.green,
      );

    } catch (error) {

      if (!mounted) return;

      _showMessage(
        'Failed to delete service: $error',
        Colors.red,
      );

    } finally {

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }


  // ==========================================
  // LOGOUT
  // ==========================================

  Future<void> _logout() async {

    final confirmed = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {

        return AlertDialog(
          title: const Text('Logout'),

          content: const Text(
            'Are you sure you want to logout?',
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {

      await _supabaseService.signOut();

      if (!mounted) return;

      // Return to Login Page
      Navigator.of(context).pushNamedAndRemoveUntil(
        '/login',
            (route) => false,
      );

    } catch (error) {

      if (!mounted) return;

      _showMessage(
        'Logout failed: $error',
        Colors.red,
      );
    }
  }


  // ==========================================
  // SHOW MESSAGE
  // ==========================================

  void _showMessage(String message, Color color) {

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
      ),
    );
  }


  // ==========================================
  // BUILD PAGE
  // ==========================================

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      // App bar
      appBar: AppBar(
        title: const Text('ServiceHub'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,

        actions: [

          // Refresh
          IconButton(
            onPressed: _isLoading ? null : _loadServices,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),

          // Logout
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),

      // Main body
      body: _buildBody(),

      // Add service button
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isLoading
            ? null
            : () => _showServiceDialog(),

        icon: const Icon(Icons.add),

        label: const Text('Add Service'),

        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
    );
  }


  // ==========================================
  // BUILD BODY
  // ==========================================

  Widget _buildBody() {

    // Loading
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    // Error
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              const Icon(
                Icons.error_outline,
                size: 55,
                color: Colors.red,
              ),

              const SizedBox(height: 15),

              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 15),

              ElevatedButton(
                onPressed: _loadServices,
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    // Empty database
    if (_services.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadServices,

        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),

          children: const [

            SizedBox(height: 150),

            Icon(
              Icons.inventory_2_outlined,
              size: 65,
              color: Colors.grey,
            ),

            SizedBox(height: 15),

            Center(
              child: Text(
                'No Services Available',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            SizedBox(height: 8),

            Center(
              child: Text(
                'Add your first service to get started.',
              ),
            ),
          ],
        ),
      );
    }

    // Display services
    return RefreshIndicator(
      onRefresh: _loadServices,

      child: ListView.builder(
        padding: const EdgeInsets.all(16),

        itemCount: _services.length,

        itemBuilder: (context, index) {

          final service = _services[index];

          return Card(
            elevation: 3,
            margin: const EdgeInsets.only(bottom: 15),

            child: ListTile(
              contentPadding: const EdgeInsets.all(12),

              // Service icon
              leading: CircleAvatar(
                radius: 25,
                backgroundColor: Colors.blue.shade50,

                child: Icon(
                  _getServiceIcon(
                    service['icon']?.toString(),
                  ),
                  color: Colors.blue,
                  size: 26,
                ),
              ),

              // Service title
              title: Text(
                service['title']?.toString() ?? 'Untitled Service',

                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),

              // Service description
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),

                child: Text(
                  service['description']?.toString() ?? '',
                ),
              ),

              // Edit and Delete buttons
              trailing: Wrap(
                spacing: 0,

                children: [

                  // Edit
                  IconButton(
                    onPressed: _isLoading
                        ? null
                        : () => _editService(service),

                    icon: const Icon(
                      Icons.edit,
                      color: Colors.blue,
                    ),

                    tooltip: 'Edit',
                  ),

                  // Delete
                  IconButton(
                    onPressed: _isLoading
                        ? null
                        : () => _confirmDelete(service),

                    icon: const Icon(
                      Icons.delete,
                      color: Colors.red,
                    ),

                    tooltip: 'Delete',
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
