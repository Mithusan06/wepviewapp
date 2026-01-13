import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'storage_service.dart';

/// Service for handling authentication (Social Login)
class AuthService {
  final StorageService _storageService;

  AuthService(this._storageService);

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  // Google Sign In
  Future<GoogleSignInAccount?> signInWithGoogle() async {
    try {
      final account = await _googleSignIn.signIn();
      if (account != null) {
        final auth = await account.authentication;
        // Save token
        await _storageService.saveAuthToken(auth.idToken ?? '');
        await _storageService.saveUserEmail(account.email);
      }
      return account;
    } catch (error) {
      print('Google Sign In Error: $error');
      return null;
    }
  }

  // Apple Sign In
  Future<AuthorizationCredentialAppleID?> signInWithApple() async {
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      // Save token
      await _storageService.saveAuthToken(credential.identityToken ?? '');
      if (credential.email != null) {
        await _storageService.saveUserEmail(credential.email!);
      }

      return credential;
    } catch (error) {
      print('Apple Sign In Error: $error');
      return null;
    }
  }

  // Facebook Sign In
  Future<LoginResult?> signInWithFacebook() async {
    try {
      final result = await FacebookAuth.instance.login(
        permissions: ['email', 'public_profile'],
      );

      if (result.status == LoginStatus.success) {
        final accessToken = result.accessToken;
        if (accessToken != null) {
          await _storageService.saveAuthToken(accessToken.tokenString);

          // Get user data
          final userData = await FacebookAuth.instance.getUserData();
          if (userData['email'] != null) {
            await _storageService.saveUserEmail(userData['email']);
          }
        }
      }

      return result;
    } catch (error) {
      print('Facebook Sign In Error: $error');
      return null;
    }
  }

  // Email/Password Sign In (Mock implementation)
  Future<bool> signInWithEmail(String email, String password) async {
    try {
      // TODO: Implement actual email/password authentication with your backend
      // For now, this is a mock implementation
      await Future.delayed(const Duration(seconds: 1));

      // Save mock token
      await _storageService.saveAuthToken('mock_token_$email');
      await _storageService.saveUserEmail(email);

      return true;
    } catch (error) {
      print('Email Sign In Error: $error');
      return false;
    }
  }

  // Sign Out
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await FacebookAuth.instance.logOut();
    await _storageService.deleteAuthToken();
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final token = await _storageService.getAuthToken();
    return token != null && token.isNotEmpty;
  }
}
