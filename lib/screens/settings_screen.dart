import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/glass_components.dart';

/// Account fields always come from Firebase, never from catalog fixtures.
class SettingsBody extends StatelessWidget {
  const SettingsBody({
    super.key,
    required this.user,
    required this.onSignOut,
    this.loading = false,
  });
  final User? user;
  final VoidCallback onSignOut;
  final bool loading;
  @override
  Widget build(BuildContext context) {
    final photo = user?.photoURL;
    final created = user?.metadata.creationTime?.toLocal();
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const BrandHeading(
                  title: 'Configuración',
                  subtitle: 'Tu perfil y tu sesión.',
                ),
                const SizedBox(height: 24),
                GlassPanel(
                  blur: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ClipOval(
                            child: SizedBox(
                              width: 72,
                              height: 72,
                              child: photo == null
                                  ? const Icon(
                                      Icons.person_outline,
                                      size: 48,
                                      color: AppColors.glow,
                                    )
                                  : Image.network(
                                      photo,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => const Icon(
                                        Icons.person_outline,
                                        size: 48,
                                        color: AppColors.glow,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            child: Text(
                              user?.displayName ?? 'Tu cuenta',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      const Divider(),
                      _field('Correo electrónico', user?.email),
                      _field('UID de Firebase', user?.uid),
                      _field(
                        'Cuenta creada',
                        created == null
                            ? null
                            : '${created.day.toString().padLeft(2, '0')}/${created.month.toString().padLeft(2, '0')}/${created.year}',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                NeonButton(
                  label: 'Cerrar sesión',
                  icon: Icons.logout,
                  loading: loading,
                  onPressed: loading ? null : onSignOut,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _field(String label, String? value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppColors.glow)),
        const SizedBox(height: 6),
        SelectableText(value?.isNotEmpty == true ? value! : 'No disponible'),
      ],
    ),
  );
}
