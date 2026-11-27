import 'package:flutter/material.dart';
import 'package:flutter_application_1/auth/cubit/auth_cubit.dart';
import 'package:flutter_application_1/auth/cubit/auth_state.dart';
import 'package:flutter_application_1/login.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  static const id = '/profile';

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final AuthCubit cubit;
  @override
  void initState() {
    super.initState();
    cubit = context.read<AuthCubit>();
    cubit.getProfile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الملف الشخصي'),
        actions: [
          IconButton(
            tooltip: 'تحديث البيانات',
            onPressed: () {
              cubit.getProfile();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('تم تحديث البيانات'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: BlocConsumer<AuthCubit, AuthState>(
                listener: (context, state) {
                  if (state.status == AuthStatus.failure) {
                    final errorMessage =
                        state.error?.message ?? 'حدث خطأ غير معروف.';
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(errorMessage),
                        backgroundColor: Colors.red,
                      ),
                    );
                  } else if (state.status == AuthStatus.unauthenticated) {
                    Navigator.of(context)
                        .pushNamedAndRemoveUntil(Login.id, (route) => false);
                  }
                },
                bloc: cubit,
                builder: (context, state) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: CircleAvatar(
                          radius: 48,
                          backgroundImage: state.profileModel.image.isNotEmpty
                              ? NetworkImage(state.profileModel.image)
                              : null,
                          onBackgroundImageError:
                              state.profileModel.image.isNotEmpty
                              ? (_, _) {}
                              : null,
                          child: state.profileModel.image.isEmpty
                              ? const Icon(Icons.person, size: 48)
                              : null,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '${state.profileModel.firstName} ${state.profileModel.lastName}',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '@${state.profileModel.username}',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: Colors.grey),
                      ),
                      const SizedBox(height: 24),
                      Card(
                        child: Column(
                          children: [
                            ListTile(
                              leading: const Icon(Icons.email_outlined),
                              title: const Text('البريد الإلكتروني'),
                              subtitle: Text(state.profileModel.email),
                            ),
                            const Divider(height: 1),
                            ListTile(
                              leading: const Icon(Icons.phone_outlined),
                              title: const Text('رقم الهاتف'),
                              subtitle: Text(state.profileModel.phone),
                            ),
                            const Divider(height: 1),
                            ListTile(
                              leading: const Icon(Icons.verified_user_outlined),
                              title: const Text('الصلاحية'),
                              subtitle: Text(state.profileModel.role),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      OutlinedButton.icon(
                        onPressed: () {
                          cubit.getProfile();
                        },
                        icon: const Icon(Icons.sync),
                        label: const Text(
                          'إعادة طلب البروفايل (اختبار التوكن)',
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
