import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/providers/auth_provider.dart';
import 'package:snaprent/core/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:snaprent/core/providers/is_loading_provider.dart';
import 'package:snaprent/core/providers/snackbar_provider.dart';

class ProfileController extends StateNotifier<void> {
  final Ref ref;
  ProfileController(this.ref) : super(null);

  Future<void> updateUserInfo({String? fullName, String? phone}) async {
    ref.read(isLoadingProvider.notifier).state = true;
    try {
      final api = ref.read(apiServiceProvider);

      final Map<String, dynamic> data = {};
      if (fullName != null) {
        data['fullName'] = fullName;
      }
      if (phone != null) {
        data['phone'] = phone;
      }

      if (data.isEmpty) {
        ref
            .read(snackbarNotifierProvider.notifier)
            .show('No changes to save.', type: SnackbarType.info);
        return;
      }

      final response = await api.put('users', data);

      if (response['success'] == true) {
        final authNotifier = ref.read(authProvider.notifier);
        authNotifier.updateUser(response['data']);
        ref
            .read(snackbarNotifierProvider.notifier)
            .show('Profile updated successfully.', type: SnackbarType.success);
      } else {
        throw Exception(response['message'] ?? 'Update failed');
      }
    } catch (e, _) {
      ref
          .read(snackbarNotifierProvider.notifier)
          .show(
            'Failed to update profile: ${e.toString()}',
            type: SnackbarType.error,
          );
    } finally {
      ref.read(isLoadingProvider.notifier).state = false;
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    ref.read(isLoadingProvider.notifier).state = true;
    try {
      if (newPassword != confirmPassword) {
        ref
            .read(snackbarNotifierProvider.notifier)
            .show('Passwords do not match', type: SnackbarType.error);
        return;
      }

      if (newPassword == currentPassword) {
        ref
            .read(snackbarNotifierProvider.notifier)
            .show(
              'Current password cannot be the same as new password',
              type: SnackbarType.error,
            );
        return;
      }

      final api = ref.read(apiServiceProvider);
      final response = await api.put('auth/change-password', {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      });

      if (response['success'] == true) {
        ref
            .read(snackbarNotifierProvider.notifier)
            .show(
              'Password changed successfully. Please log in again.',
              type: SnackbarType.success,
            );
        final authNotifier = ref.read(authProvider.notifier);
        await authNotifier.logout();
      } else {
        throw Exception(response['message'] ?? 'Failed to change password');
      }
    } catch (e, stack) {
      ref
          .read(snackbarNotifierProvider.notifier)
          .show(
            'Failed to change password: ${e.toString()}',
            type: SnackbarType.error,
          );
      debugPrintStack(stackTrace: stack);
    } finally {
      ref.read(isLoadingProvider.notifier).state = false;
    }
  }
}

final profileControllerProvider =
    StateNotifierProvider<ProfileController, void>((ref) {
      return ProfileController(ref);
    });
