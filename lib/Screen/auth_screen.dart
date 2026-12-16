import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'main_layout_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;
  bool _obscurePassword = true;
  bool _isLoading = false;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  // ============================================================
  // SUBMIT LOGIN / REGISTER
  // ============================================================

  void _submitAuth() {
    // Validate all fields first.
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Prevent multiple clicks.
    setState(() {
      _isLoading = true;
    });

    // ----------------------------------------------------------
    // DEMO AUTHENTICATION
    // ----------------------------------------------------------
    //
    // Currently this is only frontend validation.
    // There is no real database/backend authentication yet.
    //
    // After validation succeeds, open the dashboard.
    //

    Future.delayed(
      const Duration(milliseconds: 500),
          () {
        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>
            const MainLayoutScreen(),
          ),
        );
      },
    );
  }

  // ============================================================
  // EMAIL VALIDATION
  // ============================================================

  String? _validateEmail(String? value) {
    final String email =
        value?.trim() ?? '';

    if (email.isEmpty) {
      return 'Please enter your email address.';
    }

    final RegExp emailRegex = RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    );

    if (!emailRegex.hasMatch(email)) {
      return 'Please enter a valid email address.';
    }

    return null;
  }

  // ============================================================
  // PASSWORD VALIDATION
  // ============================================================

  String? _validatePassword(String? value) {
    final String password =
        value ?? '';

    if (password.isEmpty) {
      return 'Please enter your password.';
    }

    if (password.length < 6) {
      return 'Password must be at least 6 characters.';
    }

    return null;
  }

  // ============================================================
  // NAME VALIDATION
  // ============================================================

  String? _validateName(String? value) {
    final String name =
        value?.trim() ?? '';

    if (name.isEmpty) {
      return 'Please enter your full name.';
    }

    if (name.length < 2) {
      return 'Please enter a valid name.';
    }

    return null;
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();

    super.dispose();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
      const Color(0xFFF6F3ED),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding:
            const EdgeInsets.all(20),

            child: Container(
              width: 420,

              padding:
              const EdgeInsets.all(32),

              decoration:
              BoxDecoration(
                color: Colors.white,

                borderRadius:
                BorderRadius.circular(20),

                boxShadow: [
                  BoxShadow(
                    color: Colors.black
                        .withValues(
                      alpha: 0.05,
                    ),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),

              child: Form(
                key: _formKey,

                child: Column(
                  mainAxisSize:
                  MainAxisSize.min,

                  crossAxisAlignment:
                  CrossAxisAlignment
                      .stretch,

                  children: [
                    // ==================================================
                    // PAW LOGO
                    // ==================================================

                    Center(
                      child: Image.asset(
                        'assets/paw.png',

                        height: 60,

                        fit:
                        BoxFit.contain,

                        errorBuilder:
                            (
                            context,
                            error,
                            stackTrace,
                            ) {
                          return const Icon(
                            Icons.pets,

                            color:
                            Color(
                              0xFF3E2723,
                            ),

                            size: 40,
                          );
                        },
                      ),
                    ),

                    const SizedBox(
                      height: 12,
                    ),

                    // ==================================================
                    // PAWSENSE
                    // ==================================================

                    Text(
                      'PawSense',

                      textAlign:
                      TextAlign.center,

                      style: GoogleFonts
                          .playfairDisplay(
                        fontSize: 28,

                        fontWeight:
                        FontWeight.bold,

                        color:
                        const Color(
                          0xFF3E2723,
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 6,
                    ),

                    // ==================================================
                    // SUBTITLE
                    // ==================================================

                    Text(
                      isLogin
                          ? 'Welcome back! Please login.'
                          : 'Create an account to start monitoring.',

                      textAlign:
                      TextAlign.center,

                      style:
                      const TextStyle(
                        fontSize: 13,
                        color: Colors.grey,
                      ),
                    ),

                    const SizedBox(
                      height: 24,
                    ),

                    // ==================================================
                    // LOGIN / REGISTER TOGGLE
                    // ==================================================

                    Container(
                      decoration:
                      BoxDecoration(
                        color:
                        const Color(
                          0xFFEDE8DF,
                        ),

                        borderRadius:
                        BorderRadius
                            .circular(
                          10,
                        ),
                      ),

                      child: Row(
                        children: [
                          // LOGIN
                          Expanded(
                            child:
                            GestureDetector(
                              onTap: () {
                                if (!isLogin) {
                                  setState(() {
                                    isLogin =
                                    true;
                                  });

                                  _formKey
                                      .currentState
                                      ?.reset();
                                }
                              },

                              child:
                              Container(
                                padding:
                                const EdgeInsets
                                    .symmetric(
                                  vertical:
                                  10,
                                ),

                                decoration:
                                BoxDecoration(
                                  color:
                                  isLogin
                                      ? const Color(
                                    0xFF3E2723,
                                  )
                                      : Colors
                                      .transparent,

                                  borderRadius:
                                  BorderRadius
                                      .circular(
                                    10,
                                  ),
                                ),

                                child:
                                Text(
                                  'Login',

                                  textAlign:
                                  TextAlign
                                      .center,

                                  style:
                                  TextStyle(
                                    color:
                                    isLogin
                                        ? Colors
                                        .white
                                        : const Color(
                                      0xFF3E2723,
                                    ),

                                    fontWeight:
                                    FontWeight
                                        .bold,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // REGISTER
                          Expanded(
                            child:
                            GestureDetector(
                              onTap: () {
                                if (isLogin) {
                                  setState(() {
                                    isLogin =
                                    false;
                                  });

                                  _formKey
                                      .currentState
                                      ?.reset();
                                }
                              },

                              child:
                              Container(
                                padding:
                                const EdgeInsets
                                    .symmetric(
                                  vertical:
                                  10,
                                ),

                                decoration:
                                BoxDecoration(
                                  color:
                                  !isLogin
                                      ? const Color(
                                    0xFF3E2723,
                                  )
                                      : Colors
                                      .transparent,

                                  borderRadius:
                                  BorderRadius
                                      .circular(
                                    10,
                                  ),
                                ),

                                child:
                                Text(
                                  'Register',

                                  textAlign:
                                  TextAlign
                                      .center,

                                  style:
                                  TextStyle(
                                    color:
                                    !isLogin
                                        ? Colors
                                        .white
                                        : const Color(
                                      0xFF3E2723,
                                    ),

                                    fontWeight:
                                    FontWeight
                                        .bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(
                      height: 20,
                    ),

                    // ==================================================
                    // FULL NAME - REGISTER ONLY
                    // ==================================================

                    if (!isLogin) ...[
                      TextFormField(
                        controller:
                        _nameController,

                        textInputAction:
                        TextInputAction
                            .next,

                        validator:
                        _validateName,

                        decoration:
                        InputDecoration(
                          labelText:
                          'Full Name',

                          prefixIcon:
                          const Icon(
                            Icons
                                .person_outline,
                          ),

                          border:
                          OutlineInputBorder(
                            borderRadius:
                            BorderRadius
                                .circular(
                              10,
                            ),
                          ),

                          focusedBorder:
                          OutlineInputBorder(
                            borderRadius:
                            BorderRadius
                                .circular(
                              10,
                            ),

                            borderSide:
                            const BorderSide(
                              color:
                              Color(
                                0xFF3E2723,
                              ),
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(
                        height: 12,
                      ),
                    ],

                    // ==================================================
                    // EMAIL
                    // ==================================================

                    TextFormField(
                      controller:
                      _emailController,

                      keyboardType:
                      TextInputType
                          .emailAddress,

                      textInputAction:
                      TextInputAction
                          .next,

                      validator:
                      _validateEmail,

                      decoration:
                      InputDecoration(
                        labelText:
                        'Email Address',

                        prefixIcon:
                        const Icon(
                          Icons
                              .email_outlined,
                        ),

                        border:
                        OutlineInputBorder(
                          borderRadius:
                          BorderRadius
                              .circular(
                            10,
                          ),
                        ),

                        focusedBorder:
                        OutlineInputBorder(
                          borderRadius:
                          BorderRadius
                              .circular(
                            10,
                          ),

                          borderSide:
                          const BorderSide(
                            color:
                            Color(
                              0xFF3E2723,
                            ),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 12,
                    ),

                    // ==================================================
                    // PASSWORD
                    // ==================================================

                    TextFormField(
                      controller:
                      _passwordController,

                      obscureText:
                      _obscurePassword,

                      textInputAction:
                      TextInputAction
                          .done,

                      validator:
                      _validatePassword,

                      onFieldSubmitted:
                          (_) {
                        _submitAuth();
                      },

                      decoration:
                      InputDecoration(
                        labelText:
                        'Password',

                        prefixIcon:
                        const Icon(
                          Icons
                              .lock_outline,
                        ),

                        suffixIcon:
                        IconButton(
                          onPressed: () {
                            setState(() {
                              _obscurePassword =
                              !_obscurePassword;
                            });
                          },

                          icon: Icon(
                            _obscurePassword
                                ? Icons
                                .visibility_outlined
                                : Icons
                                .visibility_off_outlined,
                          ),
                        ),

                        border:
                        OutlineInputBorder(
                          borderRadius:
                          BorderRadius
                              .circular(
                            10,
                          ),
                        ),

                        focusedBorder:
                        OutlineInputBorder(
                          borderRadius:
                          BorderRadius
                              .circular(
                            10,
                          ),

                          borderSide:
                          const BorderSide(
                            color:
                            Color(
                              0xFF3E2723,
                            ),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 20,
                    ),

                    // ==================================================
                    // LOGIN / REGISTER BUTTON
                    // ==================================================

                    SizedBox(
                      height: 50,

                      child:
                      ElevatedButton(
                        onPressed:
                        _isLoading
                            ? null
                            : _submitAuth,

                        style:
                        ElevatedButton
                            .styleFrom(
                          backgroundColor:
                          const Color(
                            0xFF3E2723,
                          ),

                          disabledBackgroundColor:
                          const Color(
                            0xFF8D7A72,
                          ),

                          shape:
                          RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius
                                .circular(
                              10,
                            ),
                          ),
                        ),

                        child:
                        _isLoading
                            ? const SizedBox(
                          width: 22,
                          height: 22,
                          child:
                          CircularProgressIndicator(
                            strokeWidth:
                            2.5,
                            valueColor:
                            AlwaysStoppedAnimation<
                                Color>(
                              Colors
                                  .white,
                            ),
                          ),
                        )
                            : Text(
                          isLogin
                              ? 'Login'
                              : 'Register Account',

                          style:
                          const TextStyle(
                            color:
                            Colors
                                .white,
                            fontSize:
                            16,
                            fontWeight:
                            FontWeight
                                .w600,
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
    );
  }
}