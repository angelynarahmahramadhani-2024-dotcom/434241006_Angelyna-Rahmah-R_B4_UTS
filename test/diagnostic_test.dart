import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('Diagnostics', () async {
    print('Starting diagnostics...');
    
    // Initialize Supabase in standalone client
    final supabase = SupabaseClient(
      'https://ttdsniruuwexrmitrszm.supabase.co',
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InR0ZHNuaXJ1dXdleHJtaXRyc3ptIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODA4MzExNDksImV4cCI6MjA5NjQwNzE0OX0.Xx5ocXwCXiVmuAmJVma5rcTcq6nL4VHdTgWNQQs_qYU',
    );

    try {
      print('Querying public.users table...');
      final users = await supabase.from('users').select();
      print('Total users in public.users: ${users.length}');
      for (var u in users) {
        print(' - ID: ${u['id']}, USN: ${u['username']}, Email: ${u['email']}, Role: ${u['role']}');
      }
    } catch (e) {
      print('Error querying users table: $e');
    }

    try {
      print('\nTesting registration with new random user...');
      final email = 'test_${DateTime.now().millisecondsSinceEpoch}@mail.com';
      final password = 'password123';
      
      final authRes = await supabase.auth.signUp(
        email: email,
        password: password,
      );
      print('Auth Sign Up Success! User ID: ${authRes.user?.id}');

      if (authRes.user != null) {
        try {
          final profileRes = await supabase.from('users').insert({
            'id': authRes.user!.id,
            'username': 'test_${DateTime.now().millisecondsSinceEpoch}',
            'full_name': 'Test User',
            'email': email,
            'role': 'user',
          }).select().single();
          print('Profile Insert Success: $profileRes');
        } catch (e) {
          print('Profile Insert Failed: $e');
        }
      }
    } catch (e) {
      print('Auth Sign Up Failed: $e');
    }
  });
}
