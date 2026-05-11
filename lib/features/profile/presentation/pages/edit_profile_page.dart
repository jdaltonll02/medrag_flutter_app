import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';
import '../../domain/entities/profile_entity.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();
  late TextEditingController _firstNameController;
  late TextEditingController _secondNameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _institutionController;
  late TextEditingController _bioController;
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
  void initState() {
    super.initState();
    final state = context.read<ProfileBloc>().state;
    ProfileEntity? profile;
    if (state is ProfileLoaded) {
      profile = state.profile;
    } else if (state is ProfileUpdated) {
      profile = state.profile;
    }

    final fullName = (profile?.name ?? '').trim();
    final nameParts = fullName.isEmpty ? <String>[] : fullName.split(RegExp(r'\s+'));
    final firstName = nameParts.isNotEmpty ? nameParts.first : '';
    final secondName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

    _firstNameController = TextEditingController(text: firstName);
    _secondNameController = TextEditingController(text: secondName);
    _emailController = TextEditingController(text: profile?.email ?? '');
    _phoneController = TextEditingController(text: profile?.phone ?? '');
    _institutionController = TextEditingController(text: profile?.institution ?? '');
    _bioController = TextEditingController(text: profile?.bio ?? '');
    final initialSpecialty = profile?.specialty ?? '';
    _selectedSpecialty = _specialties.contains(initialSpecialty)
      ? initialSpecialty
      : 'General Practice';
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _secondNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _institutionController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _onSave() {
    if (_formKey.currentState!.validate()) {
      final state = context.read<ProfileBloc>().state;
      ProfileEntity? currentProfile;
      if (state is ProfileLoaded) currentProfile = state.profile;
      if (state is ProfileUpdated) currentProfile = state.profile;

      if (currentProfile != null) {
        final firstName = _firstNameController.text.trim();
        final secondName = _secondNameController.text.trim();
        final fullName = secondName.isEmpty ? firstName : '$firstName $secondName';

        final updatedProfile = ProfileEntity(
          id: currentProfile.id,
          name: fullName,
          email: _emailController.text.trim(),
          specialty: _selectedSpecialty,
          institution: _institutionController.text,
          avatarUrl: currentProfile.avatarUrl,
          createdAt: currentProfile.createdAt,
          token: currentProfile.token,
          bio: _bioController.text,
          phone: _phoneController.text.trim(),
          totalQueries: currentProfile.totalQueries,
          weeklyQueries: currentProfile.weeklyQueries,
        );
        context.read<ProfileBloc>().add(ProfileUpdatedEvent(updatedProfile));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileBloc, ProfileState>(
      listener: (context, state) {
        if (state is ProfileUpdated) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile updated successfully'), backgroundColor: AppColors.success),
          );
          context.pop();
        } else if (state is ProfileError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: AppColors.error),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Edit Profile'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
          actions: [
            TextButton(
              onPressed: _onSave,
              child: const Text('Save', style: TextStyle(color: AppColors.primaryBrand, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                _buildAvatarPicker().animate().scale(),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: _buildField('First Name', _firstNameController, Icons.person_outline, delay: 100),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildField('Second Name', _secondNameController, Icons.person_outline, delay: 140),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildSpecialtyDropdown().animate().fadeIn(delay: 200.ms).slideX(begin: -0.1),
                const SizedBox(height: 20),
                _buildField('Email', _emailController, Icons.email_outlined, delay: 240),
                const SizedBox(height: 20),
                _buildField('Phone Number', _phoneController, Icons.phone_outlined, delay: 270, required: false),
                const SizedBox(height: 20),
                _buildField('Institution', _institutionController, Icons.business_outlined, delay: 300),
                const SizedBox(height: 20),
                _buildField('Bio', _bioController, Icons.info_outline, maxLines: 3, delay: 400, required: false),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickAndUploadAvatar() async {
    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      imageQuality: 85,
    );
    if (picked == null) return;

    if (!mounted) return;
    context.read<ProfileBloc>().add(AvatarChanged(picked.path));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Uploading profile photo...')),
    );
  }

  Widget _buildAvatarPicker() {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        String? avatarUrl;
        if (state is ProfileLoaded) avatarUrl = state.profile.avatarUrl;
        if (state is ProfileUpdated) avatarUrl = state.profile.avatarUrl;

        return Center(
          child: Stack(
            children: [
              CircleAvatar(
                radius: 60,
                backgroundColor: AppColors.surface,
                backgroundImage: avatarUrl != null && avatarUrl.isNotEmpty ? NetworkImage(avatarUrl) : null,
                child: avatarUrl == null || avatarUrl.isEmpty
                    ? const Icon(Icons.person, size: 60, color: AppColors.textHint)
                    : null,
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: InkWell(
                  onTap: _pickAndUploadAvatar,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(color: AppColors.primaryBrand, shape: BoxShape.circle),
                    child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildField(
    String label,
    TextEditingController controller,
    IconData icon, {
    int maxLines = 1,
    int delay = 0,
    bool required = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.label),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: AppColors.textSecondary),
          ),
          keyboardType: label == 'Email'
              ? TextInputType.emailAddress
              : label == 'Phone Number'
                  ? TextInputType.phone
                  : TextInputType.text,
          validator: (value) {
            final text = (value ?? '').trim();
            if (required && text.isEmpty) return 'Required';
            if (label == 'Email' && text.isNotEmpty && !text.contains('@')) {
              return 'Enter a valid email';
            }
            return null;
          },
        ),
      ],
    ).animate().fadeIn(delay: delay.ms).slideX(begin: -0.1);
  }

  Widget _buildSpecialtyDropdown() {
    final dropdownItems = _specialties.toSet().toList();
    final selectedValue = dropdownItems.contains(_selectedSpecialty) ? _selectedSpecialty : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Specialty', style: AppTextStyles.label),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: selectedValue,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.medical_services_outlined, color: AppColors.textSecondary),
          ),
          items: dropdownItems.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
          onChanged: (val) => setState(() => _selectedSpecialty = val!),
        ),
      ],
    );
  }
}
