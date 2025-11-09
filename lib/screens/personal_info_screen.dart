// lib/screens/personal_info_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:email_validator/email_validator.dart';
import 'package:sales_store/constants/app_constants.dart';
import 'package:sales_store/utils/dialog_helper.dart';

class PersonalInfoScreen extends StatefulWidget {
  final String userId;

  const PersonalInfoScreen({Key? key, required this.userId}) : super(key: key);

  @override
  State<PersonalInfoScreen> createState() => _PersonalInfoScreenState();
}

class _PersonalInfoScreenState extends State<PersonalInfoScreen> {
  // Controllers
  final _nameController = TextEditingController();
  final _jobTitleController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cardController = TextEditingController();
  final _expiryDateController = TextEditingController();
  final _cvvController = TextEditingController();
  final _addressFieldsControllers = List.generate(5, (_) => TextEditingController());

  // States
  bool _isEditingAddress = false;
  bool _isEditingCard = false;
  bool _isSavingData = false;
  bool _hasError = false;

  @override
  void dispose() {
    _nameController.dispose();
    _jobTitleController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cardController.dispose();
    _expiryDateController.dispose();
    _cvvController.dispose();
    for (var controller in _addressFieldsControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF3F2),
      appBar: _buildAppBar(context),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('users')
            .doc(widget.userId)
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text(AppStrings.errorLoadingData));
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text(AppStrings.userNotFound));
          }

          final userData = snapshot.data!.data() as Map<String, dynamic>;
          _initializeControllers(userData);

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.spacing16),
            child: ListView(
              children: [
                const SizedBox(height: AppSizes.spacing16),
                _buildSectionTitle('البيانات الأساسية'),
                const SizedBox(height: AppSizes.spacing12),
                _buildTextField(
                  _nameController,
                  'الاسم',
                  Icons.person_rounded,
                  TextInputType.name,
                ),
                const SizedBox(height: AppSizes.spacing12),
                _buildTextField(
                  _jobTitleController,
                  'المسمى الوظيفي',
                  Icons.work_rounded,
                  TextInputType.text,
                ),
                const SizedBox(height: AppSizes.spacing12),
                _buildTextField(
                  _emailController,
                  'البريد الإلكتروني',
                  Icons.email_rounded,
                  TextInputType.emailAddress,
                ),
                const SizedBox(height: AppSizes.spacing12),
                _buildTextField(
                  _phoneController,
                  'رقم الهاتف',
                  Icons.phone_rounded,
                  TextInputType.phone,
                ),
                const SizedBox(height: AppSizes.spacing28),
                _buildSectionTitle('العنوان'),
                const SizedBox(height: AppSizes.spacing12),
                _buildEditableSection(
                  label: "العنوان",
                  content: _isEditingAddress
                      ? _buildAddressEditFields()
                      : _buildAddressView(),
                  onEditPressed: _handleAddressEdit,
                  isEditing: _isEditingAddress,
                ),
                const SizedBox(height: AppSizes.spacing28),
                _buildSectionTitle('بيانات الدفع'),
                const SizedBox(height: AppSizes.spacing12),
                _buildEditableSection(
                  label: "بطاقة الائتمان",
                  content: _isEditingCard
                      ? _buildCardEditField()
                      : _buildCardView(),
                  onEditPressed: _handleCardEdit,
                  isEditing: _isEditingCard,
                ),
                const SizedBox(height: AppSizes.spacing30),
                _buildSaveChangesButton(),
                const SizedBox(height: AppSizes.spacing20),
              ],
            ),
          );
        },
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFFFFF3F2),
      elevation: 0,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_rounded,
          color: Colors.black87,
          size: AppSizes.iconMedium,
        ),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'المعلومات الشخصية',
        style: TextStyle(
          color: Colors.black87,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
      centerTitle: true,
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: AppColors.primary,
        letterSpacing: 0.5,
      ),
    );
  }

  void _initializeControllers(Map<String, dynamic> userData) {
    _nameController.text = userData['name'] ?? '';
    _jobTitleController.text = userData['job_title'] ?? '';
    _emailController.text = userData['email'] ?? '';
    _phoneController.text = userData['phone'] ?? '';
    _addressController.text = userData['address'] ?? '';
    _cardController.text = userData['card_number'] ?? '';
    _expiryDateController.text = userData['expiry_date'] ?? '';
    _cvvController.text = userData['cvv'] ?? '';
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon,
    TextInputType keyboardType,
  ) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppColors.primary, size: AppSizes.iconMedium),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: AppColors.white,
          contentPadding: const EdgeInsets.symmetric(
            vertical: AppSizes.spacing12,
            horizontal: AppSizes.spacing16,
          ),
          labelStyle: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
          ),
        ),
        keyboardType: keyboardType,
        style: const TextStyle(
          color: Colors.black87,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildEditableSection({
    required String label,
    required Widget content,
    required Function onEditPressed,
    required bool isEditing,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.spacing16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => onEditPressed(),
                icon: Icon(
                  isEditing ? Icons.check_rounded : Icons.edit_rounded,
                  size: AppSizes.iconSmall,
                ),
                label: Text(
                  isEditing ? 'حفظ' : 'تعديل',
                  style: const TextStyle(fontSize: 12),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.spacing12,
                    vertical: AppSizes.spacing8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.spacing16),
          content,
        ],
      ),
    );
  }

  Widget _buildAddressEditFields() {
    return Column(
      children: List.generate(
        _addressFieldsControllers.length,
        (index) => Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSizes.spacing8),
          child: TextField(
            controller: _addressFieldsControllers[index],
            decoration: InputDecoration(
              labelText: _getAddressLabel(index),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
              ),
              filled: true,
              fillColor: Colors.grey[50],
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSizes.spacing12,
                vertical: AppSizes.spacing10,
              ),
            ),
            style: const TextStyle(fontSize: 13),
          ),
        ),
      ),
    );
  }

  String _getAddressLabel(int index) {
    const labels = [
      'الدولة',
      'المدينة',
      'الحي',
      'الشارع',
      'رقم البيت',
    ];
    return labels[index];
  }

  Widget _buildAddressView() {
    return Container(
      padding: const EdgeInsets.all(AppSizes.spacing12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
        border: Border.all(
          color: Colors.grey.withOpacity(0.1),
        ),
      ),
      child: Text(
        _addressController.text.isEmpty ? 'لم يتم إضافة عنوان' : _addressController.text,
        style: TextStyle(
          fontSize: 14,
          color: _addressController.text.isEmpty ? Colors.grey[400] : Colors.black87,
          height: 1.5,
        ),
      ),
    );
  }

  Future<void> _handleAddressEdit() async {
    if (!_isEditingAddress) {
      setState(() => _isEditingAddress = true);
    } else {
      final fullAddress = _addressFieldsControllers
          .map((controller) => controller.text.trim())
          .where((part) => part.isNotEmpty)
          .join(', ');

      if (fullAddress.isEmpty) {
        DialogHelper.showError(context, AppStrings.error, 'لا يمكن ترك العنوان فارغاً');
        return;
      }

      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(widget.userId)
            .update({'address': fullAddress});
        
        _addressController.text = fullAddress;
        
        if (mounted) {
          DialogHelper.showSuccess(
            context,
            AppStrings.success,
            'تم تحديث العنوان بنجاح',
          );
        }
      } catch (error) {
        if (mounted) {
          DialogHelper.showError(
            context,
            AppStrings.error,
            'فشل تحديث العنوان: $error',
          );
        }
      } finally {
        setState(() => _isEditingAddress = false);
      }
    }
  }

  Widget _buildCardView() {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('users')
          .doc(widget.userId)
          .get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CircularProgressIndicator();
        }
        if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
          return const Text('خطأ في تحميل بيانات البطاقة');
        }

        final userData = snapshot.data!.data() as Map<String, dynamic>;
        final cardNumber = userData['card_number'] ?? '**** **** **** ****';
        final expiryDate = userData['expiry_date'] ?? 'MM/YY';
        final cvv = userData['cvv'] ?? 'cvv';

        return Container(
          padding: const EdgeInsets.all(AppSizes.spacing14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primary.withOpacity(0.1),
                AppColors.primary.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
            border: Border.all(
              color: AppColors.primary.withOpacity(0.2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCardField('رقم البطاقة', _maskCardNumber(cardNumber)),
              const SizedBox(height: AppSizes.spacing10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: _buildCardField('تاريخ الانتهاء', expiryDate),
                  ),
                  const SizedBox(width: AppSizes.spacing16),
                  Expanded(
                    child: _buildCardField('CVV', '*' * cvv.length),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCardField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: AppSizes.spacing4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  Widget _buildCardEditField() {
    return Column(
      children: [
        TextField(
          controller: _cardController,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(16),
            _cardNumberInputFormatter(),
          ],
          decoration: InputDecoration(
            labelText: 'رقم البطاقة',
            hintText: 'أدخل رقم البطاقة',
            prefixIcon: const Icon(Icons.credit_card_rounded, color: AppColors.primary),
            errorText: _hasError && _cardController.text.replaceAll(' ', '').length != 16
                ? 'يجب أن يكون رقم البطاقة 16 رقم'
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
            ),
            filled: true,
            fillColor: AppColors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSizes.spacing12,
              vertical: AppSizes.spacing10,
            ),
          ),
        ),
        const SizedBox(height: AppSizes.spacing12),
        TextField(
          controller: _expiryDateController,
          keyboardType: TextInputType.datetime,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            _expiryDateInputFormatter(),
          ],
          decoration: InputDecoration(
            labelText: 'تاريخ الانتهاء',
            hintText: 'MM/YY',
            prefixIcon: const Icon(Icons.calendar_today_rounded, color: AppColors.primary),
            errorText: _hasError && !_isValidExpiryDate(_expiryDateController.text)
                ? 'تاريخ غير صحيح'
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
            ),
            filled: true,
            fillColor: AppColors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSizes.spacing12,
              vertical: AppSizes.spacing10,
            ),
          ),
        ),
        const SizedBox(height: AppSizes.spacing12),
        TextField(
          controller: _cvvController,
          decoration: InputDecoration(
            labelText: "CVV",
            prefixIcon: const Icon(Icons.lock_rounded, color: AppColors.primary),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
            ),
            filled: true,
            fillColor: AppColors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSizes.spacing12,
              vertical: AppSizes.spacing10,
            ),
          ),
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(3),
          ],
        ),
      ],
    );
  }

  Future<void> _handleCardEdit() async {
    if (!_isEditingCard) {
      setState(() => _isEditingCard = true);
    } else {
      if (!_isValidCardData()) {
        setState(() => _hasError = true);
        return;
      }

      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(widget.userId)
            .update({
          'card_number': _cardController.text,
          'expiry_date': _expiryDateController.text,
          'cvv': _cvvController.text,
        });

        if (mounted) {
          DialogHelper.showSuccess(
            context,
            AppStrings.success,
            'تم تحديث البطاقة بنجاح',
          );
        }

        setState(() {
          _isEditingCard = false;
          _hasError = false;
        });
      } catch (error) {
        if (mounted) {
          DialogHelper.showError(
            context,
            AppStrings.error,
            'فشل تحديث البطاقة: $error',
          );
        }
      }
    }
  }

  Widget _buildSaveChangesButton() {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
        ),
        padding: const EdgeInsets.symmetric(vertical: AppSizes.spacing12),
        elevation: 4,
      ),
      onPressed: _handleSaveData,
      child: Text(
        _isSavingData ? 'جاري الحفظ...' : 'حفظ التغييرات',
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.white,
        ),
      ),
    );
  }

  Future<void> _handleSaveData() async {
    setState(() => _isSavingData = true);

    if (!_isValidData()) {
      setState(() => _isSavingData = false);
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.userId)
          .update({
        'name': _nameController.text,
        'job_title': _jobTitleController.text,
        'email': _emailController.text,
        'phone': _phoneController.text,
      });

      if (mounted) {
        DialogHelper.showSuccess(
          context,
          AppStrings.success,
          'تم تحديث البيانات بنجاح',
        );
      }
    } catch (error) {
      if (mounted) {
        DialogHelper.showError(
          context,
          AppStrings.error,
          'فشل تحديث البيانات: $error',
        );
      }
    } finally {
      setState(() => _isSavingData = false);
    }
  }

  bool _isValidData() {
    if (_nameController.text.isEmpty ||
        _jobTitleController.text.isEmpty ||
        !EmailValidator.validate(_emailController.text) ||
        _phoneController.text.isEmpty) {
      DialogHelper.showError(
        context,
        AppStrings.error,
        'يجب ملء جميع الحقول بشكل صحيح',
      );
      return false;
    }
    return true;
  }

  bool _isValidCardData() {
    final digitsOnly = _cardController.text.replaceAll(' ', '');
    if (digitsOnly.length != 16 ||
        !_isValidExpiryDate(_expiryDateController.text) ||
        _cvvController.text.length != 3) {
      DialogHelper.showError(
        context,
        AppStrings.error,
        'يرجى التأكد من صحة جميع بيانات البطاقة',
      );
      return false;
    }
    return true;
  }

  bool _isValidExpiryDate(String date) {
    final regex = RegExp(r'^(0[1-9]|1[0-2])\/\d{2}$');
    if (!regex.hasMatch(date)) return false;

    final parts = date.split('/');
    final month = int.parse(parts[0]);
    final year = int.parse('20${parts[1]}');
    final now = DateTime.now();

    final expiryDate = DateTime(year, month + 1);
    return expiryDate.isAfter(now);
  }

  String _maskCardNumber(String cardNumber) {
    if (cardNumber.length >= 4) {
      final masked = cardNumber.replaceRange(
        0,
        cardNumber.length - 4,
        '*' * (cardNumber.length - 4),
      );
      return masked.replaceAllMapped(
        RegExp(r'(\*\*\*\*)'),
        (match) => '${match.group(0)!} ',
      );
    }
    return cardNumber;
  }

  TextInputFormatter _cardNumberInputFormatter() {
    return TextInputFormatter.withFunction((oldValue, newValue) {
      final digitsOnly = newValue.text.replaceAll(' ', '');
      final formatted = digitsOnly
          .replaceAllMapped(RegExp(r'.{1,4}'), (match) => '${match.group(0)} ')
          .trim();
      return TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    });
  }

  TextInputFormatter _expiryDateInputFormatter() {
    return TextInputFormatter.withFunction((oldValue, newValue) {
      final digitsOnly = newValue.text.replaceAll('/', '');
      if (digitsOnly.isEmpty) {
        return TextEditingValue(
          text: '',
          selection: const TextSelection.collapsed(offset: 0),
        );
      }

      final formatted = digitsOnly.replaceAllMapped(
        RegExp(r'^(\d{0,2})(\d{0,2})'),
        (match) {
          final part1 = match.group(1) ?? '';
          final part2 = match.group(2) ?? '';
          return part2.isNotEmpty ? '$part1/$part2' : part1;
        },
      );

      return TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    });
  }
}