import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../home/data/models/destination_model.dart';
import '../bloc/booking_bloc.dart';
import '../bloc/booking_event.dart';
import '../bloc/booking_state.dart';
import 'booking_confirmation_screen.dart';

/// Screen 5: "Booking Request" form — destination summary card, traveler
/// details, trip details (date + traveler count stepper), live total, and
/// "Send Booking Request". On success the BLoC emits [BookingConfirmed]
/// and we push the confirmation screen (screen 6).
class BookingRequestScreen extends StatefulWidget {
  const BookingRequestScreen({super.key, required this.destination});

  final DestinationModel destination;

  @override
  State<BookingRequestScreen> createState() => _BookingRequestScreenState();
}

class _BookingRequestScreenState extends State<BookingRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  DateTime? _departureDate;
  int _travelers = 2;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  double get _totalPrice =>
    (widget.destination.pricePerPerson * _travelers).toDouble();

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(primary: AppColors.primaryBlue),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _departureDate = picked);
  }

  void _submit() {
    if (_departureDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please choose a departure date')),
      );
      return;
    }
    if (_formKey.currentState!.validate()) {
      context.read<BookingBloc>().add(
            BookingFormSubmitted(
              destination: widget.destination,
              fullName: _fullNameController.text.trim(),
              email: _emailController.text.trim(),
              phoneNumber: _phoneController.text.trim(),
              departureDate: _departureDate!,
              travelers: _travelers,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Booking Request'),
      ),
      body: BlocConsumer<BookingBloc, BookingState>(
        listener: (context, state) {
          if (state is BookingConfirmed) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => BookingConfirmationScreen(booking: state.booking)),
            );
          } else if (state is BookingFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            );
          }
        },
        builder: (context, state) {
          final isSubmitting = state is BookingSubmitting;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Destination summary card -----------------------------
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: CachedNetworkImage(
                            imageUrl: widget.destination.imageUrl,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(widget.destination.title, style: AppTextStyles.h4),
                              const SizedBox(height: 2),
                              Text(widget.destination.location, style: AppTextStyles.bodySmall),
                              const SizedBox(height: 4),
                              Text(
                                '\$${widget.destination.pricePerPerson.toStringAsFixed(0)} · '
                                '${widget.destination.durationDays ?? 4} Days / '
                                '${widget.destination.durationNights ?? 5} Nights',
                                style: AppTextStyles.bodySmall.copyWith(color: AppColors.primaryBlue),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(duration: 300.ms),

                  const SizedBox(height: 26),

                  _SectionLabel(icon: Icons.person_outline_rounded, label: 'Your details'),
                  const SizedBox(height: 14),
                  CustomTextField(
                    label: 'Fullname',
                    hint: 'Your full name',
                    controller: _fullNameController,
                    prefixIcon: Icons.badge_outlined,
                    validator: (v) => Validators.required(v, fieldName: 'Full name'),
                  ),
                  const SizedBox(height: 14),
                  CustomTextField(
                    label: 'Email',
                    hint: 'you@example.com',
                    controller: _emailController,
                    prefixIcon: Icons.mail_outline_rounded,
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators.email,
                  ),
                  const SizedBox(height: 14),
                  CustomTextField(
                    label: 'Phone number',
                    hint: '+1239709234',
                    controller: _phoneController,
                    prefixIcon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    validator: Validators.phone,
                  ),

                  const SizedBox(height: 26),

                  _SectionLabel(icon: Icons.map_outlined, label: 'Trip details'),
                  const SizedBox(height: 14),

                  Text('Departure date', style: AppTextStyles.label),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _pickDate,
                    child: Container(
                      height: 56,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today_outlined, size: 18, color: AppColors.textMuted),
                          const SizedBox(width: 12),
                          Text(
                            _departureDate == null
                                ? 'Select a date'
                                : DateFormat('dd MMM yyyy').format(_departureDate!),
                            style: AppTextStyles.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  Text('Travelers', style: AppTextStyles.label),
                  const SizedBox(height: 8),
                  Container(
                    height: 56,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.people_outline_rounded, size: 18, color: AppColors.textMuted),
                        const SizedBox(width: 12),
                        Expanded(child: Text('$_travelers travelers', style: AppTextStyles.bodyLarge)),
                        _StepperButton(
                          icon: Icons.remove_rounded,
                          onTap: _travelers > 1 ? () => setState(() => _travelers--) : null,
                        ),
                        const SizedBox(width: 10),
                        _StepperButton(
                          icon: Icons.add_rounded,
                          onTap: () => setState(() => _travelers++),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 100.ms, duration: 300.ms),

                  const SizedBox(height: 26),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total payment', style: AppTextStyles.h4),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: Text(
                          '\$${_totalPrice.toStringAsFixed(0)}',
                          key: ValueKey(_totalPrice),
                          style: AppTextStyles.h2.copyWith(color: AppColors.primaryBlue),
                        ),
                      ),
                    ],
                  ),
                  Text('x $_travelers travelers', style: AppTextStyles.bodySmall),

                  const SizedBox(height: 26),

                  PrimaryButton(
                    label: 'Send Booking Request',
                    icon: Icons.send_rounded,
                    isLoading: isSubmitting,
                    onPressed: _submit,
                  ).animate().fadeIn(delay: 160.ms, duration: 300.ms).slideY(begin: 0.1, end: 0),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primaryBlue),
        const SizedBox(width: 8),
        Text(label, style: AppTextStyles.h4),
      ],
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: enabled ? AppColors.primaryBlue : AppColors.divider,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 16, color: Colors.white),
      ),
    );
  }
}
