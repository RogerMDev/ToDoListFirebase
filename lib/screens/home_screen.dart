import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:todolist_app/services/auth_service.dart';
import 'package:todolist_app/services/firestore_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _taskController = TextEditingController();

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  Future<void> _addTask(String uid) async {
    final taskText = _taskController.text.trim();
    if (taskText.isEmpty) return;

    await FirestoreService.addTask(uid: uid, title: taskText);
    _taskController.clear();
    if (mounted) {
      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('No hay usuario autenticado.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('TaskCanvas'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesion',
            onPressed: AuthService.signOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirestoreService.taskStream(user.uid),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Error al cargar tareas.'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];
          final doneCount = docs.where((doc) {
            final data = doc.data();
            return (data['isDone'] ?? false) as bool;
          }).length;

          return Column(
            children: [
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFD29F), Color(0xFFFFEBD4)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFF3BE8A)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hola, ${user.email ?? 'usuario'}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _badge('Total ${docs.length}'),
                        _badge('Completadas $doneCount'),
                        _badge('Pendientes ${docs.length - doneCount}'),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _taskController,
                            onSubmitted: (_) => _addTask(user.uid),
                            decoration: const InputDecoration(
                              hintText: 'Que tienes que hacer hoy?',
                              prefixIcon: Icon(Icons.edit_note_rounded),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.icon(
                          onPressed: () => _addTask(user.uid),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFE67E22),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                          ),
                          icon: const Icon(Icons.add_task),
                          label: const Text('Crear'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: docs.isEmpty
                    ? const Center(
                        child: Text('Aun no tienes tareas. Crea la primera.'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 2, 12, 12),
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          final doc = docs[index];
                          final data = doc.data();
                          final title = (data['title'] ?? '') as String;
                          final isDone = (data['isDone'] ?? false) as bool;

                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              color: isDone ? const Color(0xFFFFF2E5) : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isDone
                                    ? const Color(0xFFF1BC87)
                                    : const Color(0xFFF6D9BA),
                              ),
                            ),
                            child: ListTile(
                              leading: Checkbox(
                                value: isDone,
                                activeColor: const Color(0xFFE67E22),
                                onChanged: (_) => FirestoreService.toggleTask(
                                  uid: user.uid,
                                  taskId: doc.id,
                                  isDone: isDone,
                                ),
                              ),
                              title: Text(
                                title,
                                style: TextStyle(
                                  decoration: isDone
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                  color: isDone
                                      ? const Color(0xFF99765A)
                                      : const Color(0xFF4A2A14),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline),
                                color: const Color(0xFF9C4A11),
                                onPressed: () => FirestoreService.deleteTask(
                                  uid: user.uid,
                                  taskId: doc.id,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _badge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF6EE),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFF1BC87)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: Color(0xFF8B3D08),
        ),
      ),
    );
  }
}
