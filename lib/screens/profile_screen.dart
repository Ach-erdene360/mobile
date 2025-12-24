// Firebase Auth - Authentication
import 'package:firebase_auth/firebase_auth.dart';
// Flutter Material Design
import 'package:flutter/material.dart';
// GoRouter - Navigation
import 'package:go_router/go_router.dart';
// Provider - State management
import 'package:provider/provider.dart';

// Апп-ийн глобал state
import '../app_state.dart';
// Notification сервис
import '../services/notification_service.dart';
// Preferences сервис
import '../services/preferences_service.dart';

// ProfileScreen class - Профайл дэлгэц
// StatefulWidget - State-тэй widget (тохиргоо хадгалах)
class ProfileScreen extends StatefulWidget {
  // const constructor
  const ProfileScreen({super.key});

  // createState() - State үүсгэх
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

// _ProfileScreenState class - ProfileScreen-ийн state
// Underscore (_) prefix = private класс
class _ProfileScreenState extends State<ProfileScreen> {
  // Мэдэгдэл идэвхтэй эсэх (default: true)
  bool _notificationsEnabled = true;
  // Grid харагдац эсэх (default: true)
  bool _isGridView = true;

  // initState() - Widget анх үүсэхэд дуудагдана
  @override
  void initState() {
    super.initState(); // Эцэг классын initState дуудах
    _loadPreferences(); // Тохиргоог ачаалах
  }

  // _loadPreferences() - Тохиргоог SharedPreferences-аас ачаалах
  void _loadPreferences() {
    setState(() {
      // Мэдэгдэл тохиргоо авах
      _notificationsEnabled = PreferencesService.notificationsEnabled;
      // Grid харагдац тохиргоо авах
      _isGridView = PreferencesService.isGridView;
    });
  }

  @override
  Widget build(BuildContext context) {
    // MediaQuery ашиглан responsive дизайн
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final padding = isTablet ? 32.0 : 16.0;

    return Consumer<ApplicationState>(
      builder: (context, appState, _) {
        if (!appState.loggedIn) {
          return Semantics(
            label: 'Нэвтрэх шаардлагатай',
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.person_outline,
                    size: 64,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Профайл харахын тулд нэвтэрнэ үү',
                    style: TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 16),
                  Semantics(
                    button: true,
                    label: 'Нэвтрэх товч',
                    child: ElevatedButton(
                      onPressed: () => context.push('/sign-in'),
                      child: const Text('Нэвтрэх'),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final user = FirebaseAuth.instance.currentUser;

        return ListView(
          padding: EdgeInsets.all(padding),
          children: [
            // Профайл хэсэг
            Semantics(
              label: 'Профайл мэдээлэл',
              child: Card(
                child: Padding(
                  padding: EdgeInsets.all(padding),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: isTablet ? 60 : 50,
                        backgroundColor: Theme.of(context).primaryColor,
                        child: Text(
                          (user?.displayName ?? user?.email ?? 'U')[0]
                              .toUpperCase(),
                          style: TextStyle(
                            fontSize: isTablet ? 44 : 36,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        user?.displayName ?? 'Хэрэглэгч',
                        style: TextStyle(
                          fontSize: isTablet ? 28 : 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user?.email ?? '',
                        style: TextStyle(
                          fontSize: isTablet ? 18 : 16,
                          color: Colors.grey[600],
                        ),
                      ),
                      if (user != null && !user.emailVerified) ...[
                        const SizedBox(height: 8),
                        Semantics(
                          label: 'Имэйл баталгаажуулаагүй',
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.orange[100],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Имэйл баталгаажуулаагүй',
                              style: TextStyle(
                                color: Colors.orange[800],
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Статистик
            Semantics(
              label: 'Миний статистик',
              child: Card(
                child: Padding(
                  padding: EdgeInsets.all(padding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Миний статистик',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _StatCard(
                              icon: Icons.shopping_cart,
                              label: 'Сагсанд',
                              value: '${appState.cartItemCount}',
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _StatCard(
                              icon: Icons.favorite,
                              label: 'Дуртай',
                              value: '${appState.favoriteIds.length}',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Тохиргоо
            Semantics(
              label: 'Тохиргоо',
              child: Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Тохиргоо',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ),
                    Semantics(
                      label: 'Мэдэгдэл тохиргоо',
                      child: SwitchListTile(
                        secondary: const Icon(Icons.notifications),
                        title: const Text('Мэдэгдэл'),
                        subtitle: const Text('Шинэ бүтээгдэхүүн, хямдрал'),
                        value: _notificationsEnabled,
                        onChanged: (value) async {
                          setState(() {
                            _notificationsEnabled = value;
                          });
                          await PreferencesService.setNotificationsEnabled(
                            value,
                          );
                          if (value) {
                            await NotificationService.subscribeToTopic(
                              'promotions',
                            );
                          } else {
                            await NotificationService.unsubscribeFromTopic(
                              'promotions',
                            );
                          }
                        },
                      ),
                    ),
                    const Divider(height: 1),
                    Semantics(
                      label: 'Grid харагдац тохиргоо',
                      child: SwitchListTile(
                        secondary: const Icon(Icons.grid_view),
                        title: const Text('Grid харагдац'),
                        subtitle: const Text(
                          'Бүтээгдэхүүнийг grid эсвэл жагсаалтаар харах',
                        ),
                        value: _isGridView,
                        onChanged: (value) async {
                          setState(() {
                            _isGridView = value;
                          });
                          await PreferencesService.setGridView(value);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Бусад тохиргоо
            Card(
              child: Column(
                children: [
                  Semantics(
                    button: true,
                    label: 'Тусламж хэсэг',
                    child: ListTile(
                      leading: const Icon(Icons.help_outline),
                      title: const Text('Тусламж'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        _showHelpDialog(context);
                      },
                    ),
                  ),
                  const Divider(height: 1),
                  Semantics(
                    button: true,
                    label: 'Апп-ын тухай',
                    child: ListTile(
                      leading: const Icon(Icons.info_outline),
                      title: const Text('Апп-ын тухай'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        showAboutDialog(
                          context: context,
                          applicationName: 'Shopping App',
                          applicationVersion: '1.0.0',
                          applicationIcon: const FlutterLogo(size: 48),
                          applicationLegalese:
                              '© 2024 Shopping App\n'
                              'Firebase Authentication, Firestore, FCM ашигласан',
                          children: [
                            const SizedBox(height: 16),
                            const Text(
                              'Онцлогууд:',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            const Text('• Firebase Auth бүртгэл/нэвтрэх'),
                            const Text('• HTTP API бүтээгдэхүүн авах'),
                            const Text('• Сагс, дуртай Firebase-д хадгалах'),
                            const Text('• Сэтгэгдэл бичих/унших'),
                            const Text('• Push notification'),
                          ],
                        );
                      },
                    ),
                  ),
                  const Divider(height: 1),
                  Semantics(
                    button: true,
                    label: 'FCM токен харах',
                    child: ListTile(
                      leading: const Icon(Icons.key),
                      title: const Text('FCM Token'),
                      subtitle: const Text('Push notification токен'),
                      trailing: const Icon(Icons.copy),
                      onTap: () async {
                        final token = await NotificationService.getToken();
                        if (context.mounted) {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('FCM Token'),
                              content: SelectableText(
                                token ?? 'Token олдсонгүй',
                                style: const TextStyle(fontSize: 12),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Хаах'),
                                ),
                              ],
                            ),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Гарах товч
            Semantics(
              button: true,
              label: 'Системээс гарах',
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Гарах уу?'),
                        content: const Text(
                          'Та системээс гарахдаа итгэлтэй байна уу?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Үгүй'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Тийм'),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      await FirebaseAuth.instance.signOut();
                      if (context.mounted) {
                        context.go('/');
                      }
                    }
                  },
                  icon: const Icon(Icons.logout, color: Colors.red),
                  label: const Text(
                    'Гарах',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        );
      },
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Тусламж'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHelpItem(
                Icons.shopping_bag,
                'Бүтээгдэхүүн',
                'Бүтээгдэхүүн дээр дарж дэлгэрэнгүйг харна',
              ),
              const SizedBox(height: 12),
              _buildHelpItem(
                Icons.favorite,
                'Дуртай',
                'Зүрхэн дээр дарж дуртайд нэмнэ',
              ),
              const SizedBox(height: 12),
              _buildHelpItem(
                Icons.shopping_cart,
                'Сагс',
                'Сагсанд нэмэх товч дээр дарна',
              ),
              const SizedBox(height: 12),
              _buildHelpItem(
                Icons.comment,
                'Сэтгэгдэл',
                'Бүтээгдэхүүний дэлгэрэнгүй хэсэгт сэтгэгдэл бичнэ',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Ойлголоо'),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpItem(IconData icon, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 24, color: Theme.of(context).primaryColor),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(
                description,
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label: $value',
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor.withAlpha(26),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Icon(icon, color: Theme.of(context).primaryColor),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
            Text(label, style: TextStyle(color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }
}
