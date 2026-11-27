import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/profile_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_application_1/auth/cubit/auth_cubit.dart';
import 'package:flutter_application_1/auth/cubit/auth_state.dart';

class PasswordVisibilityCubit extends Cubit<bool> {
  PasswordVisibilityCubit() : super(false);

  void toggle() => emit(!state);
}

class Login extends StatefulWidget {
  const Login({super.key});
  static const id = '/';
  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _usernameController;
  late final TextEditingController _passwordController;
  late final PasswordVisibilityCubit _passwordVisibilityCubit;

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController();
    _passwordController = TextEditingController();
    // _authCubit = AuthCubit(
    //   authRepo: AuthRepo(authService: AuthService(dioClient: DioClient())),
    // );
    _passwordVisibilityCubit = PasswordVisibilityCubit();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _passwordVisibilityCubit.close();
    super.dispose();
  }

  void _submit() {
    final cubit = context.read<AuthCubit>();
    if (cubit.state.status == AuthStatus.loading ||
        !_formKey.currentState!.validate()) {
      return;
    }
    FocusScope.of(context).unfocus();

    cubit.logIn(
      username: _usernameController.text,
      password: _passwordController.text,
    );
    log(
      'Login button pressed with username: ${_usernameController.text} and password: ${_passwordController.text}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AuthCubit>();

    return Scaffold(
      appBar: AppBar(title: const Text('تسجيل الدخول')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.lock_outline, size: 56),
                    const SizedBox(height: 16),
                    Text(
                      'مرحبًا بعودتك',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'أدخل بيانات حسابك للمتابعة',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 32),
                    TextFormField(
                      controller: _usernameController,
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.username],
                      autocorrect: false,
                      decoration: const InputDecoration(
                        labelText: 'اسم المستخدم',
                        hintText: 'أدخل اسم المستخدم',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'أدخل اسم المستخدم';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    BlocBuilder<PasswordVisibilityCubit, bool>(
                      bloc: _passwordVisibilityCubit,
                      builder: (context, isPasswordVisible) {
                        return TextFormField(
                          controller: _passwordController,
                          obscureText: !isPasswordVisible,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.password],
                          onFieldSubmitted: (_) => _submit(),
                          decoration: InputDecoration(
                            labelText: 'كلمة المرور',
                            hintText: 'أدخل كلمة المرور',
                            border: const OutlineInputBorder(),
                            prefixIcon: const Icon(Icons.key_outlined),
                            suffixIcon: IconButton(
                              tooltip: isPasswordVisible
                                  ? 'إخفاء كلمة المرور'
                                  : 'إظهار كلمة المرور',
                              onPressed: _passwordVisibilityCubit.toggle,
                              icon: Icon(
                                isPasswordVisible
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                              ),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'أدخل كلمة المرور';
                            }
                            return null;
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    BlocConsumer<AuthCubit, AuthState>(
                      bloc: cubit,
                      listener: (context, state) {
                        if (ModalRoute.of(context)?.isCurrent != true) return;
                        final messenger = ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar();
                        log("Hiding current snackbar.");
                        if (state.status == AuthStatus.success) {
                          log("Login successful, navigating to ProfileScreen.");
                          Navigator.pushReplacementNamed(
                            context,
                            ProfileScreen.id,
                          );
                        } else if (state.status == AuthStatus.failure) {
                          log("Login failed, showing error snackbar.");
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(
                                state.error?.message ??
                                    'تعذر تسجيل الدخول. حاول مرة أخرى.',
                              ),
                            ),
                          );
                        }
                      },
                      builder: (context, state) {
                        final isLoading = state.status == AuthStatus.loading;
                        return FilledButton(
                          onPressed: isLoading ? null : _submit,
                          child: isLoading
                              ? const SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('تسجيل الدخول'),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
