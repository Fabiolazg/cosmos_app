import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/space_theme.dart';
import 'main_navigation_container.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({Key? key}) : super(key: key);

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _auth = FirebaseAuth.instance;
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLogin = true;
  bool _isLoading = false;

  Future<void> _submitAuth() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      if (_isLogin) {
        // Realiza o Login Real
        await _auth.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
      } else {
        // Realiza o Registro Real
        await _auth.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
      }

      // Se deu certo, navega direto para o App Principal limpando a pilha
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const MainNavigationContainer()),
        );
      }
    } on FirebaseAuthException catch (e) {
      String message = 'Ocorreu um erro na autenticação.';
      if (e.code == 'user-not-found') message = 'Nenhum usuário encontrado com este e-mail.';
      if (e.code == 'wrong-password') message = 'Senha incorreta.';
      if (e.code == 'email-already-in-use') message = 'Este e-mail já está cadastrado.';
      if (e.code == 'weak-password') message = 'A senha digitada é muito fraca.';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro inesperado de conexão.'), backgroundColor: Colors.redAccent),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.rocket_launch, size: 80, color: SpaceTheme.accentBlue),
                const SizedBox(height: 16),
                Text(
                  _isLogin ? 'Cosmos App' : 'Criar Conta Cósmica',
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: SpaceTheme.textPrimary),
                  textAlign: TextAlign.justify,
                ),
                Text(
                  _isLogin ? 'Explore o universo com dados reais' : 'Cadastre-se para favoritar suas imagens',
                  style: const TextStyle(fontSize: 14, color: SpaceTheme.textSecondary),
                  textAlign: TextAlign.justify,
                ),
                const SizedBox(height: 40),

                // Campo de E-mail
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: SpaceTheme.textPrimary),
                  decoration: const InputDecoration(
                    labelText: 'E-mail',
                    prefixIcon: Icon(Icons.email_outlined, color: SpaceTheme.textSecondary),
                  ),
                  validator: (value) => (value == null || !value.contains('@')) ? 'Insira um e-mail válido' : null,
                ),
                const SizedBox(height: 16),

                // Campo de Senha
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  style: const TextStyle(color: SpaceTheme.textPrimary),
                  decoration: const InputDecoration(
                    labelText: 'Senha',
                    prefixIcon: Icon(Icons.lock_outlined, color: SpaceTheme.textSecondary),
                  ),
                  validator: (value) => (value == null || value.length < 6) ? 'A senha deve ter pelo menos 6 caracteres' : null,
                ),
                const SizedBox(height: 24),

                // Botão de Ação Principal
                ElevatedButton(
                  onPressed: _isLoading ? null : _submitAuth,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(_isLogin ? 'Entrar' : 'Cadastrar Perfil', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 16),

                // Alternador de Modo (Login / Cadastro)
                TextButton(
                  onPressed: () => setState(() => _isLogin = !_isLogin),
                  child: Text(
                    _isLogin ? 'Não tem uma conta? Cadastre-se' : 'Já possui uma conta? Faça Login',
                    style: const TextStyle(color: SpaceTheme.accentBlue),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}