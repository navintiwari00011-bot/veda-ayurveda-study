import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'main.dart' show DashboardPage;

final supabase = Supabase.instance.client;

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder<AuthState>(
    stream: supabase.auth.onAuthStateChange,
    builder: (context, snapshot) {
      if (supabase.auth.currentSession == null) return const SignInPage();
      return FutureBuilder<Map<String, dynamic>?>(
        future: supabase.from('profiles').select('role').eq('id', supabase.auth.currentUser!.id).maybeSingle(),
        builder: (context, profile) {
          if (profile.connectionState == ConnectionState.waiting) return const Scaffold(body: Center(child: CircularProgressIndicator()));
          if (profile.hasError) return Scaffold(body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Text('Profile load failed: ${profile.error}'))));
          return const DashboardPage();
        },
      );
    },
  );
}

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});
  @override State<SignInPage> createState() => _SignInPageState();
}
class _SignInPageState extends State<SignInPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool busy = false, create = false, hide = true;
  String? error, info;
  Future<void> submit() async {
    setState(() { busy = true; error = null; info = null; });
    try {
      if (create) {
        final result = await supabase.auth.signUp(email: email.text.trim(), password: password.text);
        info = result.session == null ? 'Account created. Verify your email, then sign in.' : 'Account created.';
      } else {
        await supabase.auth.signInWithPassword(email: email.text.trim(), password: password.text);
      }
    } on AuthException catch (e) { error = e.message; } catch (e) { error = e.toString(); }
    finally { if (mounted) setState(() => busy = false); }
  }
  @override void dispose() { email.dispose(); password.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF6F8F5),
    body: Center(child: SingleChildScrollView(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440), child: Card(margin: const EdgeInsets.all(22), child: Padding(padding: const EdgeInsets.all(24), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const CircleAvatar(radius: 30, backgroundColor: Color(0xFF164B3F), child: Text('V', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold))),
      const SizedBox(height: 16), const Text('VEDA AYURVEDA STUDY', textAlign: TextAlign.center, style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: Color(0xFF164B3F))),
      const SizedBox(height: 6), Text(create ? 'Create your student account' : 'Sign in to continue', textAlign: TextAlign.center), const SizedBox(height: 24),
      TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder())), const SizedBox(height: 12),
      TextField(controller: password, obscureText: hide, decoration: InputDecoration(labelText: 'Password', border: const OutlineInputBorder(), suffixIcon: IconButton(icon: Icon(hide ? Icons.visibility : Icons.visibility_off), onPressed: () => setState(() => hide = !hide)))),
      if (error != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(error!, style: const TextStyle(color: Colors.red))),
      if (info != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(info!, style: const TextStyle(color: Colors.green))),
      const SizedBox(height: 18), FilledButton(onPressed: busy ? null : submit, child: busy ? const CircularProgressIndicator() : Text(create ? 'Create account' : 'Sign in')),
      TextButton(onPressed: busy ? null : () => setState(() { create = !create; error = null; info = null; }), child: Text(create ? 'Already registered? Sign in' : 'New student? Create account')),
      const Text('New accounts are Students. Admin access is assigned securely in Supabase.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.black54)),
    ]))))),
  );
}

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});
  @override Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;
    if (user == null) return const SignInPage();
    return Scaffold(appBar: AppBar(title: const Text('Account')), body: FutureBuilder<Map<String, dynamic>?>(
      future: supabase.from('profiles').select('role, full_name').eq('id', user.id).maybeSingle(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        final role = snap.data?['role']?.toString() ?? 'student';
        return ListView(padding: const EdgeInsets.all(20), children: [
          const CircleAvatar(radius: 32, child: Icon(Icons.person, size: 32)), const SizedBox(height: 12),
          Text(user.email ?? '', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 8),
          Center(child: Chip(label: Text(role.toUpperCase()), avatar: Icon(role == 'admin' ? Icons.admin_panel_settings : Icons.school))),
          if (role == 'admin') ...[const SizedBox(height: 16), FilledButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminPanelPage())), icon: const Icon(Icons.dashboard_customize), label: const Text('Open Admin Content Panel'))],
          const SizedBox(height: 12), OutlinedButton.icon(onPressed: () async { await supabase.auth.signOut(); if (context.mounted) Navigator.popUntil(context, (r) => r.isFirst); }, icon: const Icon(Icons.logout), label: const Text('Sign out')),
        ]);
      },
    ));
  }
}

class AdminPanelPage extends StatefulWidget {
  const AdminPanelPage({super.key});
  @override State<AdminPanelPage> createState() => _AdminPanelPageState();
}
class _AdminPanelPageState extends State<AdminPanelPage> {
  final subject = TextEditingController(), chapter = TextEditingController(), title = TextEditingController(), url = TextEditingController(), description = TextEditingController();
  String type = 'note'; bool busy = false; String? message;
  Future<void> run(Future<void> Function() action) async {
    setState(() { busy = true; message = null; });
    try { await action(); message = 'Saved as draft. Review before publishing.'; }
    on PostgrestException catch (e) { message = 'Database error: ${e.message}'; } catch (e) { message = e.toString(); }
    finally { if (mounted) setState(() => busy = false); }
  }
  Future<void> addSubject() => run(() async { await supabase.from('subjects').insert({'name': subject.text.trim(), 'is_published': false}); subject.clear(); });
  Future<void> addChapter() => run(() async { final row = await supabase.from('subjects').select('id').eq('name', subject.text.trim()).single(); await supabase.from('chapters').insert({'subject_id': row['id'], 'title': chapter.text.trim(), 'is_published': false}); chapter.clear(); });
  Future<void> addResource() => run(() async { await supabase.from('learning_resources').insert({'title': title.text.trim(), 'resource_type': type, 'resource_url': url.text.trim().isEmpty ? null : url.text.trim(), 'description': description.text.trim(), 'is_published': false}); title.clear(); url.clear(); description.clear(); });
  @override void dispose() { subject.dispose(); chapter.dispose(); title.dispose(); url.dispose(); description.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Admin Content Panel')), body: FutureBuilder<Map<String, dynamic>?>(
    future: supabase.from('profiles').select('role').eq('id', supabase.auth.currentUser!.id).maybeSingle(),
    builder: (context, role) {
      if (role.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
      if (role.data?['role'] != 'admin') return const Center(child: Text('Admin access required.'));
      return ListView(padding: const EdgeInsets.all(18), children: [
        const Text('Create study content', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)), const SizedBox(height: 6), const Text('New content is saved as draft.'), const SizedBox(height: 18),
        const Text('1. Add subject', style: TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 8),
        TextField(controller: subject, onChanged: (_) => setState(() {}), decoration: const InputDecoration(labelText: 'Subject name', border: OutlineInputBorder())), const SizedBox(height: 8),
        FilledButton(onPressed: busy || subject.text.trim().isEmpty ? null : addSubject, child: const Text('Save subject draft')), const SizedBox(height: 20),
        const Text('2. Add chapter to the subject above', style: TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 8),
        TextField(controller: chapter, onChanged: (_) => setState(() {}), decoration: const InputDecoration(labelText: 'Chapter title', border: OutlineInputBorder())), const SizedBox(height: 8),
        FilledButton(onPressed: busy || subject.text.trim().isEmpty || chapter.text.trim().isEmpty ? null : addChapter, child: const Text('Save chapter draft')), const SizedBox(height: 20),
        const Text('3. Add note / video / PYQ link', style: TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 8),
        TextField(controller: title, onChanged: (_) => setState(() {}), decoration: const InputDecoration(labelText: 'Resource title', border: OutlineInputBorder())), const SizedBox(height: 8),
        DropdownButtonFormField<String>(value: type, items: const [DropdownMenuItem(value: 'note', child: Text('Study note')), DropdownMenuItem(value: 'video', child: Text('Video lecture')), DropdownMenuItem(value: 'pyq', child: Text('Previous paper reference'))], onChanged: (v) => setState(() => type = v ?? 'note'), decoration: const InputDecoration(labelText: 'Type')),
        const SizedBox(height: 8), TextField(controller: url, decoration: const InputDecoration(labelText: 'URL (optional)', border: OutlineInputBorder())), const SizedBox(height: 8),
        TextField(controller: description, maxLines: 3, decoration: const InputDecoration(labelText: 'Description / note text', border: OutlineInputBorder())), const SizedBox(height: 8),
        FilledButton(onPressed: busy || title.text.trim().isEmpty ? null : addResource, child: const Text('Save resource draft')),
        if (busy) const LinearProgressIndicator(), if (message != null) Padding(padding: const EdgeInsets.only(top: 14), child: Text(message!)),
      ]);
    },
  ));
}
