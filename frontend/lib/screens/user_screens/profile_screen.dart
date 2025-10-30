import 'package:flutter/material.dart';
import 'package:flutter_intl_phone_field/flutter_intl_phone_field.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import 'package:snaprent/core/controllers/profile_controller.dart';
import 'package:snaprent/core/providers/auth_provider.dart';
import 'package:snaprent/core/providers/is_loading_provider.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/widgets/user_widgets/change_user_password/change_password_modal.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late final TextEditingController nameController;
  late final TextEditingController phoneController;
  late final ValueNotifier<bool> _hasChangesNotifier;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController();
    phoneController = TextEditingController();
    _hasChangesNotifier = ValueNotifier<bool>(false);

    // Listen for changes on both controllers
    nameController.addListener(_updateHasChanges);
    phoneController.addListener(_updateHasChanges);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final user = ref.watch(authProvider).value?.user;
    if (user != null) {
      if (nameController.text.isEmpty) {
        nameController.text = user.fullName;
      }
      if (phoneController.text.isEmpty) {
        phoneController.text = user.phone;
      }
    }
  }

  void _updateHasChanges() {
    final user = ref.read(authProvider).value?.user;
    if (user == null) return;

    // Check for changes in both fields
    final bool hasChangesNow =
        nameController.text.trim() != user.fullName ||
        phoneController.text.trim() != user.phone;
    _hasChangesNotifier.value = hasChangesNow;
  }

  @override
  void dispose() {
    nameController.removeListener(_updateHasChanges);
    phoneController.removeListener(_updateHasChanges);
    nameController.dispose();
    phoneController.dispose();
    _hasChangesNotifier.dispose();
    super.dispose();
  }

  void _updateUserInfo() {
    ref
        .read(profileControllerProvider.notifier)
        .updateUserInfo(
          fullName: nameController.text,
          phone: phoneController.text,
        );
  }

  void navigateToAddProperty() {
    context.push('/add_property');
  }

  Widget _buildProfileItem({
    required String label,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Card(
      elevation: 2,
      shadowColor: Colors.grey.shade200,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        title: Text(label, style: const TextStyle(fontSize: 16)),
        trailing:
            trailing ??
            (onTap != null
                ? const Icon(Icons.arrow_forward_ios, size: 16)
                : null),
        onTap: onTap,
      ),
    );
  }

  Widget _buildEditableCard({
    required String label,
    required TextEditingController controller,
  }) {
    return Card(
      elevation: 2,
      shadowColor: Colors.grey.shade200,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: label,
            border: InputBorder.none,
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneCard({
    required String label,
    required String phoneNumber,
    required VoidCallback onEditTap,
  }) {
    return SizedBox(
      width: double.infinity,
      child: Card(
        elevation: 2,
        shadowColor: Colors.grey.shade200,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.symmetric(vertical: 8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(phoneNumber, style: const TextStyle(fontSize: 16)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onEditTap,
                child: const Icon(Icons.edit, color: Colors.indigo, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditPhoneDialog(String currentPhone) {
    final formKey = GlobalKey<FormState>();
    final tempController = TextEditingController(text: currentPhone);
    final user = ref.read(authProvider).value!.user;

    showDialog(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context)!;

        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Text(l10n.editPhoneNumber),
          content: Form(
            key: formKey,
            child: IntlPhoneField(
              controller: tempController,
              initialValue: user?.phone,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              validator: (phone) {
                if (phone == null || phone.number.isEmpty) {
                  return l10n.enterPhone;
                }
                if (!phone.isValidNumber()) {
                  return l10n.invalidPhoneNumber;
                }
                return null;
              },
            ),
          ),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.cancel),
                ),
                Consumer(
                  builder: (context, ref, child) {
                    final isLoading = ref.watch(isLoadingProvider);
                    return ElevatedButton(
                      onPressed: isLoading
                          ? null
                          : () async {
                              if (formKey.currentState!.validate()) {
                                final newPhone = tempController.text;
                                if (newPhone != user?.phone) {
                                  await ref
                                      .read(profileControllerProvider.notifier)
                                      .updateUserInfo(phone: newPhone);
                                }
                                if (mounted) {
                                  Navigator.of(context).pop();
                                }
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                      ),
                      child: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              l10n.save,
                              style: TextStyle(color: Colors.white),
                            ),
                    );
                  },
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildShimmerProfile() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: const CircleAvatar(radius: 50, backgroundColor: Colors.grey),
        ),
        const SizedBox(height: 16),
        _buildShimmerCard(),
        _buildShimmerCard(),
        _buildShimmerCard(),
      ],
    );
  }

  Widget _buildShimmerCard() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.symmetric(vertical: 8),
        child: const SizedBox(height: 60, width: double.infinity),
      ),
    );
  }

  void _showChangePasswordDrawer() async {
    final results = await showGeneralDialog(
      context: context,
      barrierLabel: "Change Password Drawer",
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.4),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, __, ___) {
        final double screenHeight = MediaQuery.of(context).size.height;
        final double screenWidth = MediaQuery.of(context).size.width;

        return Align(
          alignment: Alignment.bottomCenter,
          child: Material(
            type: MaterialType.transparency,
            child: Container(
              width: screenWidth,
              height: screenHeight,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(0),
                  topRight: Radius.circular(0),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const ChangePasswordDrawer(),
            ),
          ),
        );
      },
      transitionBuilder: (_, animation, __, child) {
        return SlideTransition(
          position: Tween(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        );
      },
    );

    if (results != null && results is Map<String, dynamic>) {
      final currentPass = results['current'] as String;
      final newPass = results['newPass'] as String;
      final confirmPass = results['confirmPass'] as String;

      ref
          .read(profileControllerProvider.notifier)
          .changePassword(
            currentPassword: currentPass,
            newPassword: newPass,
            confirmPassword: confirmPass,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isLoading = ref.watch(isLoadingProvider);

    final user = authState.value?.user;
    final isDataAvailable = authState.value?.user != null;

    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: Stack(
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            width: MediaQuery.of(context).size.width,
            child: Container(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: user?.image != null
                      ? NetworkImage(user!.image as String)
                      : const AssetImage('assets/test/profile_pic.jpg')
                            as ImageProvider,
                  fit: BoxFit.cover,
                ),
              ),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color.fromARGB(75, 0, 0, 0),
                      Color.fromARGB(195, 0, 0, 0),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
          ),
          DraggableScrollableSheet(
            initialChildSize: 0.65,
            minChildSize: 0.5,
            maxChildSize: 0.85,
            builder: (context, scrollController) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      offset: Offset(0, -3),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: !isDataAvailable
                      ? _buildShimmerProfile()
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 50,
                              backgroundImage: user!.image != null
                                  ? NetworkImage(user.image as String)
                                  : const AssetImage(
                                          'assets/test/profile_pic.jpg',
                                        )
                                        as ImageProvider,
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Text(
                                  "${l10n.general}",
                                  style: const TextStyle(
                                    color: Colors.indigo,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            _buildEditableCard(
                              label: "${l10n.fullName}",
                              controller: nameController,
                            ),
                            SizedBox(
                              width: double.infinity,
                              child: Card(
                                elevation: 2,
                                shadowColor: Colors.grey.shade200,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "${l10n.email}",
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.grey,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        user.email,
                                        style: const TextStyle(fontSize: 16),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            _buildPhoneCard(
                              label: "${l10n.phone}",
                              phoneNumber: user.phone,
                              onEditTap: () => _showEditPhoneDialog(user.phone),
                            ),
                            const SizedBox(height: 20),
                            ValueListenableBuilder<bool>(
                              valueListenable: _hasChangesNotifier,
                              builder: (context, hasChanges, child) {
                                if (!hasChanges) return const SizedBox.shrink();
                                return ElevatedButton(
                                  onPressed: isLoading ? null : _updateUserInfo,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.indigo,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 40,
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: isLoading
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                          ),
                                        )
                                      : Text(
                                          "${l10n.update}",
                                          style: const TextStyle(
                                            fontSize: 16,
                                            color: Colors.white,
                                          ),
                                        ),
                                );
                              },
                            ),
                            Row(
                              children: [
                                Text(
                                  "${l10n.properties}",
                                  style: const TextStyle(
                                    color: Colors.indigo,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            _buildProfileItem(
                              label: "${l10n.myProperties}",
                              trailing: const Icon(Icons.home),
                              onTap: () => context.push('/my_properties'),
                            ),
                            const SizedBox(height: 20),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                "${l10n.privacyPolicies}",
                                style: const TextStyle(
                                  color: Colors.indigo,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            if (user.provider != "google")
                              _buildProfileItem(
                                label: "${l10n.changePassword}",
                                onTap: _showChangePasswordDrawer,
                              ),
                            _buildProfileItem(
                              label: "${l10n.privacyPolicy}",
                              onTap: () => context.push('/privacy_policy'),
                            ),
                            const SizedBox(height: 200),
                          ],
                        ),
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 70.0),
        child: FloatingActionButton(
          onPressed: navigateToAddProperty,
          backgroundColor: Colors.indigo,
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
