import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'services/auth_service.dart' show AuthFailure, mapAuthError;

const Color _teal = Color(0xFF00796B);

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _usernameController;

  bool _saving = false;
  bool _signingOut = false;

  @override
  void initState() {
    super.initState();
    final user = Supabase.instance.client.auth.currentUser;
    _usernameController = TextEditingController(text: _usernameFrom(user));
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  String _usernameFrom(User? user) {
    final raw = user?.userMetadata?['username'];
    return raw is String ? raw.trim() : '';
  }

  String _formatMemberSince(String? raw) {
    if (raw == null || raw.trim().isEmpty) return 'Unknown';
    final trimmed = raw.trim();
    final parsed = DateTime.tryParse(trimmed);
    if (parsed == null) {
      return trimmed.length >= 10 ? trimmed.substring(0, 10) : trimmed;
    }
    final month = parsed.month.toString().padLeft(2, '0');
    final day = parsed.day.toString().padLeft(2, '0');
    final year = parsed.year.toString().padLeft(4, '0');
    return '$year-$month-$day';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _friendlyError(Object error) {
    if (error is AuthFailure) return error.message;
    if (error is AuthException) return mapAuthError(error).message;
    if (error is PostgrestException) {
      if (error.code == '23505') {
        return 'That username is already taken. Please choose another.';
      }
      if (error.message.isNotEmpty) return error.message;
    }
    return 'Could not save your changes. Check your connection and try again.';
  }

  bool _isMissingProfilesTable(PostgrestException error) {
    final message = error.message.toLowerCase();
    return error.code == '42P01' ||
        error.code == 'PGRST205' ||
        message.contains('could not find the table') ||
        message.contains('does not exist');
  }

  Future<void> _updateProfileRow(
    SupabaseClient client,
    String userId,
    String username,
  ) async {
    try {
      await client
          .from('profiles')
          .update({'username': username})
          .eq('id', userId);
    } on PostgrestException catch (error) {
      if (_isMissingProfilesTable(error)) return;
      rethrow;
    }
  }

  Future<void> _saveChanges() async {
    if (_saving || _signingOut) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final client = Supabase.instance.client;
    final auth = client.auth;
    final user = auth.currentUser;
    if (user == null) {
      _showMessage('You are not signed in. Please sign in again.');
      return;
    }

    final username = _usernameController.text.trim();
    setState(() => _saving = true);

    try {
      final metadata = Map<String, dynamic>.from(
        user.userMetadata ?? const <String, dynamic>{},
      );
      metadata['username'] = username;

      await auth.updateUser(UserAttributes(data: metadata));
      await _updateProfileRow(client, user.id, username);

      if (!mounted) return;
      _usernameController.text = username;
      setState(() => _saving = false);
      _showMessage('Profile updated successfully.');
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      _showMessage(_friendlyError(error));
    }
  }

  Future<void> _signOut() async {
    if (_signingOut || _saving) return;
    final auth = Supabase.instance.client.auth;
    setState(() => _signingOut = true);

    try {
      await auth.signOut();
      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (error) {
      if (!mounted) return;
      if (auth.currentUser == null) {
        Navigator.of(context).popUntil((route) => route.isFirst);
        return;
      }
      setState(() => _signingOut = false);
      _showMessage(
        error is AuthFailure
            ? error.message
            : 'Could not sign out. Please try again.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final user = Supabase.instance.client.auth.currentUser;
    final username = _usernameFrom(user);
    final email = user?.email ?? '';
    final avatarSource = username.isNotEmpty ? username : email;
    final trimmedAvatarSource = avatarSource.trim();
    final initial = trimmedAvatarSource.isEmpty
        ? '?'
        : trimmedAvatarSource.substring(0, 1).toUpperCase();
    final displayName = username.isNotEmpty ? username : email;

    return Scaffold(
      appBar: AppBar(title: const Text('Your Account')),
      body: SafeArea(
        child: user == null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.account_circle_outlined,
                        size: 56,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No signed-in account found.',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Sign in to view and edit your account details.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 540),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: CircleAvatar(
                            radius: 44,
                            backgroundColor: _teal,
                            child: Text(
                              initial,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          displayName,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Trackiva account',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    'Account Details',
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Your sign-in email is managed by Supabase Auth.',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  _ReadOnlyInfo(
                                    icon: Icons.mail_outline_rounded,
                                    label: 'Email',
                                    value: email.isEmpty
                                        ? 'Not available'
                                        : email,
                                  ),
                                  const SizedBox(height: 12),
                                  _ReadOnlyInfo(
                                    icon: Icons.calendar_today_outlined,
                                    label: 'Member since',
                                    value: _formatMemberSince(user.createdAt),
                                  ),
                                  const SizedBox(height: 18),
                                  TextFormField(
                                    controller: _usernameController,
                                    textInputAction: TextInputAction.done,
                                    autofillHints: const [
                                      AutofillHints.username,
                                    ],
                                    onFieldSubmitted: (_) => _saveChanges(),
                                    decoration: const InputDecoration(
                                      labelText: 'Username',
                                      prefixIcon: Icon(
                                        Icons.person_outline_rounded,
                                      ),
                                    ),
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'Please enter a username';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 18),
                                  SizedBox(
                                    height: 50,
                                    child: FilledButton.icon(
                                      onPressed: _saving || _signingOut
                                          ? null
                                          : _saveChanges,
                                      style: FilledButton.styleFrom(
                                        backgroundColor: _teal,
                                        foregroundColor: Colors.white,
                                        disabledBackgroundColor: _teal
                                            .withValues(alpha: 0.45),
                                        disabledForegroundColor: Colors.white,
                                      ),
                                      icon: _saving
                                          ? const SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Colors.white,
                                              ),
                                            )
                                          : const Icon(Icons.save_rounded),
                                      label: Text(
                                        _saving ? 'Saving...' : 'Save Changes',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 50,
                          child: OutlinedButton.icon(
                            onPressed: _saving || _signingOut ? null : _signOut,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: colorScheme.error,
                              side: BorderSide(
                                color: colorScheme.error.withValues(
                                  alpha: 0.75,
                                ),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: _signingOut
                                ? SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: colorScheme.error,
                                    ),
                                  )
                                : const Icon(Icons.logout_rounded),
                            label: Text(
                              _signingOut ? 'Signing out...' : 'Sign Out',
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

class _ReadOnlyInfo extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ReadOnlyInfo({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(
          alpha: theme.brightness == Brightness.dark ? 0.35 : 0.55,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.7),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: colorScheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
