import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:todolist_app/services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isRegisterMode = false;
  bool _isLoading = false;
  String _errorMessage = '';

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      if (_isRegisterMode) {
        await AuthService.register(email: email, password: password);
      } else {
        await AuthService.signIn(email: email, password: password);
      }
    } on FirebaseAuthException catch (e) {
      setState(() => _errorMessage = _mapFirebaseAuthError(e));
    } catch (_) {
      setState(() => _errorMessage = 'Ha ocurrido un error inesperado.');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _mapFirebaseAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'El email no es valido.';
      case 'user-disabled':
        return 'La cuenta esta deshabilitada.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Credenciales incorrectas.';
      case 'email-already-in-use':
        return 'Ese email ya esta registrado.';
      case 'weak-password':
        return 'La contrasena es demasiado debil (minimo 6 caracteres).';
      case 'too-many-requests':
        return 'Demasiados intentos. Prueba mas tarde.';
      default:
        return e.message ?? 'No se pudo completar la autenticacion.';
    }
  }

  void _setMode(bool registerMode) {
    if (_isLoading) return;
    setState(() {
      _isRegisterMode = registerMode;
      _errorMessage = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFD6AD), Color(0xFFFFF7EE)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),
                    Text(
                      'TaskCanvas',
                      style: Theme.of(context).textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Organiza tus tareas privadas en la nube',
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Card(
                      clipBehavior: Clip.antiAlias,
                      color: const Color(0xFFFFFBF7),
                      child: Padding(
                        padding: const EdgeInsets.all(22),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFE8D3),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                padding: const EdgeInsets.all(4),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: FilledButton(
                                        onPressed: () => _setMode(false),
                                        style: FilledButton.styleFrom(
                                          backgroundColor: _isRegisterMode
                                              ? Colors.transparent
                                              : const Color(0xFFE67E22),
                                          foregroundColor: _isRegisterMode
                                              ? const Color(0xFF8C3C06)
                                              : Colors.white,
                                          elevation: 0,
                                        ),
                                        child: const Text('Entrar'),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: FilledButton(
                                        onPressed: () => _setMode(true),
                                        style: FilledButton.styleFrom(
                                          backgroundColor: _isRegisterMode
                                              ? const Color(0xFFE67E22)
                                              : Colors.transparent,
                                          foregroundColor: _isRegisterMode
                                              ? Colors.white
                                              : const Color(0xFF8C3C06),
                                          elevation: 0,
                                        ),
                                        child: const Text('Registrarse'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 18),
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                decoration: const InputDecoration(
                                  labelText: 'Email',
                                  prefixIcon: Icon(Icons.mail_outline),
                                ),
                                validator: (value) {
                                  final email = (value ?? '').trim();
                                  if (email.isEmpty) return 'El email es obligatorio.';
                                  final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
                                  if (!emailRegex.hasMatch(email)) {
                                    return 'Formato de email invalido.';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _passwordController,
                                obscureText: true,
                                decoration: const InputDecoration(
                                  labelText: 'Contrasena',
                                  prefixIcon: Icon(Icons.lock_outline_rounded),
                                ),
                                validator: (value) {
                                  final password = (value ?? '').trim();
                                  if (password.isEmpty) {
                                    return 'La contrasena es obligatoria.';
                                  }
                                  if (_isRegisterMode && password.length < 6) {
                                    return 'Debe tener al menos 6 caracteres.';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 18),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton.icon(
                                  onPressed: _isLoading ? null : _submit,
                                  style: FilledButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 15),
                                    backgroundColor: const Color(0xFFE67E22),
                                    foregroundColor: Colors.white,
                                  ),
                                  icon: _isLoading
                                      ? const SizedBox(
                                          height: 18,
                                          width: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Icon(
                                          _isRegisterMode
                                              ? Icons.person_add_alt_1
                                              : Icons.login_rounded,
                                        ),
                                  label: Text(
                                    _isRegisterMode ? 'Crear cuenta' : 'Acceder ahora',
                                  ),
                                ),
                              ),
                              if (_errorMessage.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.red.shade50,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: Colors.red.shade200),
                                  ),
                                  child: Text(
                                    _errorMessage,
                                    style: const TextStyle(color: Color(0xFF9A1C1C)),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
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
    );
  }
}
