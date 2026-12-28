
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';
import '../models/user_model.dart';
import '../database/database_helper.dart';

class AuthController extends GetxController {
  final AuthService _authService = AuthService();

  var isLoading = false.obs;
  var errorMessage = ''.obs;

  // REGISTER
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      User? user = await _authService.registerUser(
        name: name,
        email: email,
        password: password,
      );

      if (user != null) {
        UserModel userModel = UserModel(
          name: name,
          email: email,
        );

        await DatabaseHelper.instance.saveProfile(
          userModel.name,
          userModel.email,
        );

        return true;
      }

      return false;
    } on FirebaseAuthException catch (e) {
      errorMessage.value = e.message ?? 'Registration failed';
      return false;
    } catch (e) {
      errorMessage.value = 'Something went wrong';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // LOGIN
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      User? user = await _authService.loginUser(
        email: email,
        password: password,
      );

      if (user != null) {
        String name = user.displayName ?? '';

        await DatabaseHelper.instance.saveProfile(
          name,
          user.email ?? email,
        );

        return true;
      }

      return false;
    } on FirebaseAuthException catch (e) {
      errorMessage.value = e.message ?? 'Login failed';
      return false;
    } catch (e) {
      errorMessage.value = 'Something went wrong';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // FORGOT PASSWORD
  Future<bool> resetPassword(String email) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      await _authService.resetPassword(email);
      return true;
    } on FirebaseAuthException catch (e) {
      errorMessage.value = e.message ?? 'Password reset failed';
      return false;
    } catch (e) {
      errorMessage.value = 'Something went wrong';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // LOGOUT
  Future<void> logout() async {
    try {
      isLoading.value = true;
      await _authService.logoutUser();
    } catch (e) {
      errorMessage.value = 'Logout failed';
    } finally {
      isLoading.value = false;
    }
  }
}
