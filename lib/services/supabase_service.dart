

import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {

  // Get Supabase client
  final SupabaseClient _supabase = Supabase.instance.client;

  // ==============================
  // AUTHENTICATION
  // ==============================

  // Register new user
  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) async {
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
    );

    return response;
  }

  // Login existing user
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );

    return response;
  }

  // Logout user
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }


  // ==============================
  // CREATE SERVICE
  // ==============================

  Future<void> addService({
    required String title,
    required String description,
    required String icon,
  }) async {

    // Get current logged-in user
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Please login first.');
    }

    // Insert new service into Supabase
    await _supabase.from('services').insert({
      'user_id': user.id,
      'title': title.trim(),
      'description': description.trim(),
      'icon': icon.trim(),
    });
  }


  // ==============================
  // READ SERVICES
  // ==============================

  Future<List<Map<String, dynamic>>> getServices() async {

    final data = await _supabase
        .from('services')
        .select()
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(data);
  }


  // ==============================
  // UPDATE SERVICE
  // ==============================

  Future<void> updateService({
    required String id,
    required String title,
    required String description,
    required String icon,
  }) async {

    await _supabase.from('services').update({
      'title': title.trim(),
      'description': description.trim(),
      'icon': icon.trim(),
    }).eq('id', id);
  }


  // ==============================
  // DELETE SERVICE
  // ==============================

  Future<void> deleteService({
    required String id,
  }) async {

    await _supabase
        .from('services')
        .delete()
        .eq('id', id);
  }
}
