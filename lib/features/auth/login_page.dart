import 'package:flutter/material.dart';
import 'package:mochi_stok/core/theme.dart';
import 'package:mochi_stok/widgets/app_notice.dart';
import 'package:mochi_stok/widgets/main_shell.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  // Key menghubungkan form dengan proses validasi saat tombol Masuk ditekan.
  final _formKey = GlobalKey<FormState>();
  // Controller menyimpan nilai yang diketik pengguna pada masing-masing field.
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  late final AnimationController _entranceController;
  late final Animation<double> _cardFade;
  late final Animation<Offset> _cardSlide;
  late final Animation<double> _logoScale;
  bool _isLoading = false;
  bool _passwordObscured = true;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..forward();
    _cardFade = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOut,
    );
    _cardSlide = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: Curves.easeOutCubic,
          ),
        );
    _logoScale = Tween<double>(begin: 0.82, end: 1).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0, 0.75, curve: Curves.easeOutBack),
      ),
    );
  }

  @override
  void dispose() {
    // Controller dibersihkan agar tidak menyisakan resource setelah halaman ditutup.
    _usernameController.dispose();
    _passwordController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    final username = _usernameController.text.trim();
    final password = _passwordController.text;

    // Simulasi delay proses login 1 detik
    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    // Validasi dummy sederhana: menerima username 'admin' dan password 'admin123'
    if (username == 'admin' && password == 'admin123') {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const MainShell()),
      );
    } else {
      final usernameIsInvalid = username != 'admin';
      final passwordIsInvalid = password != 'admin123';
      final message = switch ((usernameIsInvalid, passwordIsInvalid)) {
        (true, true) => 'Username dan password salah.',
        (true, false) => 'Username salah.',
        (false, true) => 'Password salah.',
        (false, false) => 'Username atau password salah.',
      };
      AppNotice.show(context, message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [MochiTheme.canvas, Color(0xFFFFEEE8)],
            ),
          ),
          child: Center(
            // Lebar form dibatasi agar tetap nyaman dibaca pada layar besar.
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // ScrollView menjaga form tetap dapat dijangkau saat layar pendek atau keyboard muncul.
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: FadeTransition(
                            key: const ValueKey('login-card-fade'),
                            opacity: _cardFade,
                            child: SlideTransition(
                              key: const ValueKey('login-card-slide'),
                              position: _cardSlide,
                              child: Container(
                                padding: const EdgeInsets.fromLTRB(
                                  24,
                                  28,
                                  24,
                                  24,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(28),
                                  border: Border.all(color: MochiTheme.outline),
                                  boxShadow: [
                                    BoxShadow(
                                      color: MochiTheme.primary.withValues(
                                        alpha: 0.10,
                                      ),
                                      blurRadius: 32,
                                      offset: const Offset(0, 14),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ScaleTransition(
                                      scale: _logoScale,
                                      child: const _MochiLogo(),
                                    ),
                                    const SizedBox(height: 12),
                                    const Text(
                                      'Mochi Stock',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: MochiTheme.ink,
                                        fontSize: 24,
                                        fontWeight: FontWeight.w800,
                                        height: 1.15,
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    Center(
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: MochiTheme.honeySoft,
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 7,
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.auto_awesome_rounded,
                                                color: Color(0xFFB36B00),
                                                size: 15,
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                'STOK RAPI, PRODUKSI LANCAR',
                                                style: TextStyle(
                                                  color: MochiTheme.ink
                                                      .withValues(alpha: 0.8),
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.w800,
                                                  letterSpacing: 0.7,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    Center(
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          maxWidth: 340,
                                        ),
                                        child: Form(
                                          // Validator di bawah dijalankan melalui key ini saat submit dipanggil.
                                          key: _formKey,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.stretch,
                                            children: [
                                              const _FieldLabel('Username'),
                                              const SizedBox(height: 5),
                                              TextFormField(
                                                controller: _usernameController,
                                                textInputAction:
                                                    TextInputAction.next,
                                                autofillHints: const [
                                                  AutofillHints.username,
                                                ],
                                                decoration: InputDecoration(
                                                  prefixIcon: Icon(
                                                    Icons
                                                        .person_outline_rounded,
                                                    color: MochiTheme.muted,
                                                    size: 20,
                                                  ),
                                                  hintText: 'Masukkan username',
                                                ),
                                                validator: (value) {
                                                  // trim memastikan input yang hanya berisi spasi dianggap kosong.
                                                  if (value == null ||
                                                      value.trim().isEmpty) {
                                                    return 'Username wajib diisi.';
                                                  }
                                                  return null;
                                                },
                                              ),
                                              const SizedBox(height: 12),
                                              const _FieldLabel('Password'),
                                              const SizedBox(height: 5),
                                              TextFormField(
                                                controller: _passwordController,
                                                // Sembunyikan karakter password untuk menjaga privasi saat diketik.
                                                obscureText: _passwordObscured,
                                                textInputAction:
                                                    TextInputAction.done,
                                                autofillHints: const [
                                                  AutofillHints.password,
                                                ],
                                                onFieldSubmitted: (_) =>
                                                    _submit(),
                                                decoration: InputDecoration(
                                                  prefixIcon: Icon(
                                                    Icons.lock_outline_rounded,
                                                    color: MochiTheme.muted,
                                                    size: 20,
                                                  ),
                                                  hintText: 'Masukkan password',
                                                  suffixIcon: IconButton(
                                                    key: const ValueKey(
                                                      'password-visibility-toggle',
                                                    ),
                                                    tooltip: _passwordObscured
                                                        ? 'Tampilkan password'
                                                        : 'Sembunyikan password',
                                                    onPressed: () => setState(
                                                      () => _passwordObscured =
                                                          !_passwordObscured,
                                                    ),
                                                    icon: Icon(
                                                      _passwordObscured
                                                          ? Icons
                                                                .visibility_off_rounded
                                                          : Icons
                                                                .visibility_rounded,
                                                      color: MochiTheme.muted,
                                                      size: 20,
                                                    ),
                                                  ),
                                                ),
                                                validator: (value) {
                                                  if (value == null ||
                                                      value.isEmpty) {
                                                    return 'Password wajib diisi.';
                                                  }
                                                  return null;
                                                },
                                              ),
                                              const SizedBox(height: 18),
                                              SizedBox(
                                                height: 50,
                                                child: FilledButton(
                                                  onPressed: _isLoading
                                                      ? null
                                                      : _submit,
                                                  style: FilledButton.styleFrom(
                                                    backgroundColor:
                                                        MochiTheme.primary,
                                                    foregroundColor:
                                                        Colors.white,
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            14,
                                                          ),
                                                    ),
                                                    elevation: 2,
                                                    shadowColor: MochiTheme
                                                        .primary
                                                        .withValues(alpha: 0.3),
                                                    textStyle: const TextStyle(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                  child: _isLoading
                                                      ? const SizedBox(
                                                          width: 20,
                                                          height: 20,
                                                          child:
                                                              CircularProgressIndicator(
                                                                strokeWidth:
                                                                    2.5,
                                                                color: Colors
                                                                    .white,
                                                              ),
                                                        )
                                                      : const Text('Masuk'),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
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

// Widget kecil ini menyamakan gaya label pada field username dan password.
class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: MochiTheme.ink,
        fontSize: 11,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

// Logo dipisahkan agar pengaturan aset dan aksesibilitasnya terpusat.
class _MochiLogo extends StatelessWidget {
  const _MochiLogo();

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/mochi_madu_logo.png',
      height: 116,
      fit: BoxFit.contain,
      semanticLabel: 'Logo Mochi Madu Premium Quality',
    );
  }
}
