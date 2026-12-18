import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/controller/auth_controller/auth_controller.dart';
import 'package:emart_seller/views/auth_screen/signup_screen.dart';
import 'package:emart_seller/views/home/home.dart';
import 'package:emart_seller/views/widget/common_textfield.dart';
import 'package:emart_seller/views/widget/loading_indicator.dart';
import 'package:emart_seller/views/widget/ourButton.dart';
import 'package:get/get.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final AuthController controller = Get.put(AuthController());

  void _showForgotPasswordDialog() {
    final resetCtrl =
        TextEditingController(text: controller.emailController.text.trim());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Reset Password',
          style: TextStyle(fontWeight: FontWeight.w700, color: slateText),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter your seller account email to receive a password reset link.',
              style: TextStyle(color: mutedText, fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: resetCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                hintText: emailHint,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                isDense: true,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: indigoAccent,
              foregroundColor: white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              final emailText = resetCtrl.text.trim();
              if (emailText.isEmpty || !emailText.contains('@')) {
                VxToast.show(context, msg: 'Please enter a valid email');
                return;
              }
              Navigator.pop(ctx);
              await controller.resetPassword(emailText, context);
            },
            child: const Text('Send Link'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogin() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    controller.isLoading(true);
    final value = await controller.loginMethod(context: context);
    controller.isLoading(false);
    if (value != null && mounted) {
      VxToast.show(context, msg: "Logged In");
      Get.offAll(() => const Home());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [purpleColor, indigoAccent],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: white.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Image.asset(
                            icLogo,
                            height: 44,
                            width: 44,
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'SELLER STUDIO',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                appname,
                                style: TextStyle(
                                  color: white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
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
                              loginto,
                              style: TextStyle(
                                color: slateText,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Manage your products, orders, and storefront',
                              style: TextStyle(color: mutedText, fontSize: 13),
                            ),
                            const SizedBox(height: 20),
                            customTextField(
                              label: email,
                              hint: emailHint,
                              controller: controller.emailController,
                              keyboardType: TextInputType.emailAddress,
                              prefixIcon: const Icon(
                                Icons.email_outlined,
                                color: indigoAccent,
                                size: 20,
                              ),
                              validator: (val) {
                                final v = val?.trim() ?? '';
                                if (v.isEmpty) return 'Email is required';
                                if (!v.contains('@')) {
                                  return 'Enter a valid email';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            customTextField(
                              label: password,
                              hint: passHint,
                              ispass: controller.obscurePassword.value,
                              controller: controller.passController,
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
                                onPressed: () => controller.obscurePassword
                                    .toggle(),
                              ),
                              validator: (val) {
                                if ((val ?? '').isEmpty) {
                                  return 'Password is required';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: _showForgotPasswordDialog,
                                child: const Text(
                                  forgotPassword,
                                  style: TextStyle(
                                    color: indigoAccent,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            controller.isLoading.value
                                ? SizedBox(
                                    height: 48,
                                    child: loadingIndicator(),
                                  )
                                : commonButton(
                                    title: login,
                                    onPress: _handleLogin,
                                  ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'New seller? ',
                                  style: TextStyle(
                                      color: mutedText, fontSize: 13),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      Get.to(() => const SignupScreen()),
                                  child: const Text(
                                    'Create Seller Account',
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
                  const SizedBox(height: 20),
                  const Center(
                    child: Text(
                      anyProblem,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: mutedText, fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Center(
                    child: Text(
                      credit,
                      style: TextStyle(
                        color: mutedText,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
