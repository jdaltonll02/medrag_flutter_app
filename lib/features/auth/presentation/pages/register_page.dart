import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/primary_button.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _institutionController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String _selectedSpecialty = 'General Practice';
  final List<String> _specialties = [
    'General Practice',
    'Cardiology',
    'Neurology',
    'Oncology',
    'Radiology',
    'Pediatrics',
    'Surgery',
    'Other'
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _institutionController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onRegister() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthBloc>().add(
            RegisterRequested(
              name: _nameController.text,
              email: _emailController.text,
              specialty: _selectedSpecialty,
              institution: _institutionController.text,
              password: _passwordController.text,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          context.go('/query');
        } else if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: AppColors.error),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Create Account'),
          shape: null,
          backgroundColor: Colors.transparent,
          bottom: null,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuthTextField(
                  label: 'Full Name',
                  hint: 'Dr. Jane Smith',
                  controller: _nameController,
                  prefixIcon: Icons.person_outline,
                  validator: (value) => value == null || value.isEmpty ? 'Please enter your name' : null,
                ).animate().slideX(begin: -0.1, delay: 0.ms),
                const SizedBox(height: 16),
                AuthTextField(
                  label: 'Email Address',
                  hint: 'doctor@hospital.com',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.email_outlined,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Please enter your email';
                    if (!value.contains('@')) return 'Please enter a valid email';
                    return null;
                  },
                ).animate().slideX(begin: -0.1, delay: 50.ms),
                const SizedBox(height: 16),
                _buildSpecialtyDropdown(),
                const SizedBox(height: 16),
                AuthTextField(
                  label: 'Institution',
                  hint: 'Central Hospital',
                  controller: _institutionController,
                  prefixIcon: Icons.business_outlined,
                  validator: (value) => value == null || value.isEmpty ? 'Please enter your institution' : null,
                ).animate().slideX(begin: -0.1, delay: 150.ms),
                const SizedBox(height: 16),
                AuthTextField(
                  label: 'Password',
                  hint: '••••••••',
                  controller: _passwordController,
                  isPassword: true,
                  prefixIcon: Icons.lock_outline,
                  validator: (value) => value != null && value.length < 6 ? 'Min 6 characters' : null,
                ).animate().slideX(begin: -0.1, delay: 200.ms),
                const SizedBox(height: 16),
                AuthTextField(
                  label: 'Confirm Password',
                  hint: '••••••••',
                  controller: _confirmPasswordController,
                  isPassword: true,
                  prefixIcon: Icons.lock_clock_outlined,
                  validator: (value) => value != _passwordController.text ? 'Passwords do not match' : null,
                ).animate().slideX(begin: -0.1, delay: 250.ms),
                const SizedBox(height: 32),
                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    return PrimaryButton(
                      label: 'Create Account',
                      onPressed: _onRegister,
                      isLoading: state is AuthLoading,
                    );
                  },
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Already have an account? ", style: AppTextStyles.bodyMedium),
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Text(
                        'Sign In',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.primaryBrand,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSpecialtyDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Medical Specialty', style: AppTextStyles.label),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedSpecialty,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.medical_services_outlined, color: AppColors.textSecondary),
          ),
          items: _specialties.map((String specialty) {
            return DropdownMenuItem(
              value: specialty,
              child: Text(specialty, style: AppTextStyles.bodyMedium),
            );
          }).toList(),
          onChanged: (String? newValue) {
            if (newValue != null) {
              setState(() => _selectedSpecialty = newValue);
            }
          },
        ),
      ],
    ).animate().slideX(begin: -0.1, delay: 100.ms);
  }
}
