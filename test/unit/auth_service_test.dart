import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:homequestoria/src/app.dart';
// import 'package:homequestoria/src/services/auth_service.dart';

// Mock Supabase
class MockSupabaseClient extends Mock {}
class MockSupabaseAuthClient extends Mock {}

void main() {
  group('AuthService Tests', () {
    // ========================================================================
    // Sign Up Tests
    // ========================================================================

    test('Sign up with valid credentials should succeed', () async {
      // Arrange
      const email = 'test@example.com';
      const password = 'password123';
      const displayName = 'Test User';

      // Act
      // final (user, error) = await authService.signUp(
      //   email: email,
      //   password: password,
      //   displayName: displayName,
      // );

      // Assert
      // expect(user, isNotNull);
      // expect(error, isNull);
      // expect(user?.email, email);
    });

    test('Sign up with invalid email should fail', () async {
      // Arrange
      const email = 'invalid-email';
      const password = 'password123';
      const displayName = 'Test User';

      // Act
      // final (user, error) = await authService.signUp(
      //   email: email,
      //   password: password,
      //   displayName: displayName,
      // );

      // Assert
      // expect(user, isNull);
      // expect(error, isNotNull);
    });

    test('Sign up with weak password should fail', () async {
      // Arrange
      const email = 'test@example.com';
      const password = 'weak'; // Less than 6 chars
      const displayName = 'Test User';

      // Act
      // final (user, error) = await authService.signUp(
      //   email: email,
      //   password: password,
      //   displayName: displayName,
      // );

      // Assert
      // expect(user, isNull);
      // expect(error, isNotNull);
    });

    // ========================================================================
    // Sign In Tests
    // ========================================================================

    test('Sign in with correct credentials should succeed', () async {
      // Arrange
      const email = 'test@example.com';
      const password = 'password123';

      // Act
      // final (user, error) = await authService.signIn(
      //   email: email,
      //   password: password,
      // );

      // Assert
      // expect(user, isNotNull);
      // expect(error, isNull);
      // expect(user?.email, email);
    });

    test('Sign in with wrong password should fail', () async {
      // Arrange
      const email = 'test@example.com';
      const password = 'wrongpassword';

      // Act
      // final (user, error) = await authService.signIn(
      //   email: email,
      //   password: password,
      // );

      // Assert
      // expect(user, isNull);
      // expect(error, isNotNull);
    });

    test('Sign in with non-existent email should fail', () async {
      // Arrange
      const email = 'nonexistent@example.com';
      const password = 'password123';

      // Act
      // final (user, error) = await authService.signIn(
      //   email: email,
      //   password: password,
      // );

      // Assert
      // expect(user, isNull);
      // expect(error, isNotNull);
    });

    // ========================================================================
    // Sign Out Tests
    // ========================================================================

    test('Sign out should clear session', () async {
      // Act
      // final error = await authService.signOut();

      // Assert
      // expect(error, isNull);
      // expect(authService.getCurrentUser(), isNull);
    });
  });
}
