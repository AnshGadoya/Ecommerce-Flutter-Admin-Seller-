import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/controller/auth_controller/auth_controller.dart';
import 'package:emart_seller/views/home/home.dart';
import 'package:emart_seller/views/widget/common_textfield.dart';
import 'package:emart_seller/views/widget/loading_indicator.dart';
import 'package:emart_seller/views/widget/ourButton.dart';
import 'package:get/get.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final AuthController controller = Get.find<AuthController>();

  final _nameCtrl = TextEditingController();
  final _shopCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _shopCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSignup() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    controller.isLoading(true);
    final value = await controller.signupMethod(
      name: _nameCtrl.text,
      shopName: _shopCtrl.text,
      email: _emailCtrl.text,
      password: _passCtrl.text,
      context: context,
    );
    controller.isLoading(false);
    if (value != null && mounted) {
      VxToast.show(context, msg: "Seller Account Created");
      Get.offAll(() => const Home());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        backgroundColor: scaffoldBg,
        leading: const BackButton(color: slateText),
        title: const Text(
          'Create Seller Account',
          style: TextStyle(
            color: slateText,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: cardBorder),
                ),
                child: Form(
                  key: _formKey,
                  child: Obx(
                    () => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Start Selling on $appname',
                          style: TextStyle(
                            color: slateText,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Register your vendor profile to list products and manage orders',
                          style: TextStyle(color: mutedText, fontSize: 13),
                        ),
                        const SizedBox(height: 20),
                        customTextField(
                          label: 'Full Name',
                          hint: nameHint,
                          controller: _nameCtrl,
                          prefixIcon: const Icon(
                            Icons.person_outline_rounded,
                            color: indigoAccent,
                            size: 20,
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Name is required'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        customTextField(
                          label: shopName,
                          hint: 'e.g. Urban Electronics',
                          controller: _shopCtrl,
                          prefixIcon: const Icon(
                            Icons.storefront_outlined,
                            color: indigoAccent,
                            size: 20,
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Shop name is required'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        customTextField(
                          label: email,
                          hint: emailHint,
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          prefixIcon: const Icon(
                            Icons.email_outlined,
                            color: indigoAccent,
                            size: 20,
                          ),
                          validator: (val) {
                            final v = val?.trim() ?? '';
                            if (v.isEmpty) return 'Email is required';
                            if (!v.contains('@')) return 'Enter a valid email';
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        customTextField(
                          label: password,
                          hint: passHint,
                          ispass: controller.obscurePassword.value,
                          controller: _passCtrl,
                          prefixIcon: const Icon(
                            Icons.lock_outline_rounded,
                            color: indigoAccent,
                            size: 20,
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              controller.obscurePassword.value
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: mutedText,
                              size: 20,
                            ),
                            onPressed: () =>
                                controller.obscurePassword.toggle(),
                          ),
                          validator: (val) {
                            if ((val ?? '').length < 6) {
                              return 'Password must be at least 6 characters';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        customTextField(
                          label: confirmpassword,
                          hint: passHint,
                          ispass: controller.obscureConfirmPassword.value,
                          controller: _confirmPassCtrl,
                          prefixIcon: const Icon(
                            Icons.lock_outline_rounded,
                            color: indigoAccent,
                            size: 20,
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              controller.obscureConfirmPassword.value
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: mutedText,
                              size: 20,
                            ),
                            onPressed: () =>
                                controller.obscureConfirmPassword.toggle(),
                          ),
                          validator: (val) {
                            if (val != _passCtrl.text) {
                              return 'Passwords do not match';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        controller.isLoading.value
                            ? SizedBox(height: 48, child: loadingIndicator())
                            : commonButton(
                                title: 'Create Seller Account',
                                onPress: _handleSignup,
                              ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'Already a seller? ',
                              style: TextStyle(color: mutedText, fontSize: 13),
                            ),
                            TextButton(
                              onPressed: () => Get.back(),
                              child: const Text(
                                login,
                                style: TextStyle(
                                  color: indigoAccent,
                                  fontWeight: FontWeight.w700,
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
            ),
          ),
        ),
      ),
    );
  }
}
