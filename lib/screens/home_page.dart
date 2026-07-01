import 'package:flutter/material.dart';
import '../models/task.dart';
import '../database/database_helper.dart';
import 'task_form_page.dart'; // Mantido apenas o import relativo correto

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Task> _allTasks = [];
  List<Task> _visibleTasks = [];

  bool _showCompleted = false;
  int? _filterPriority; // null = qualquer prioridade
  DateTime? _filterDate; // null = qualquer data

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final tasks = await DatabaseHelper.instance.readAllTasks();
    setState(() {
      _allTasks = tasks;
      _applyFilters();
    });
  }

  void _applyFilters() {
    _visibleTasks = _allTasks.where((task) {
      if (task.isCompleted != _showCompleted) return false;

      if (_filterPriority != null && task.priority != _filterPriority) {
        return false;
      }

      if (_filterDate != null) {
        final d = task.dateTime;
        if (d.year != _filterDate!.year ||
            d.month != _filterDate!.month ||
            d.day != _filterDate!.day) {
          return false;
        }
      }
      return true;
    }).toList();

    _visibleTasks.sort((a, b) => a.dateTime.compareTo(b.dateTime));
  }

  Future<void> _toggleCompleted(Task task) async {
    final updated = Task(
      id: task.id,
      description: task.description,
      dateTime: task.dateTime,
      priority: task.priority,
      isCompleted: !task.isCompleted,
    );
    await DatabaseHelper.instance.update(updated);
    _loadTasks();
  }

  Future<void> _deleteTask(Task task) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir tarefa'),
        content: const Text('Tem certeza que deseja excluir esta tarefa?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      await DatabaseHelper.instance.delete(task.id!);
      _loadTasks();
    }
  }

  Future<void> _openFilterDialog() async {
    int? tempPriority = _filterPriority;
    DateTime? tempDate = _filterDate;

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setStateDialog) {
            return AlertDialog(
              title: const Text('Filtros'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int?>(
                    initialValue:
                        tempPriority, // AJUSTE: Alterado de initialValue para value
                    decoration: const InputDecoration(labelText: 'Prioridade'),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('Todas')),
                      DropdownMenuItem(value: 1, child: Text('Baixa')),
                      DropdownMenuItem(value: 2, child: Text('Média')),
                      DropdownMenuItem(value: 3, child: Text('Alta')),
                    ],
                    onChanged: (value) =>
                        setStateDialog(() => tempPriority = value),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      tempDate == null
                          ? 'Qualquer data'
                          : '${tempDate!.day.toString().padLeft(2, '0')}/${tempDate!.month.toString().padLeft(2, '0')}/${tempDate!.year}',
                    ),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: tempDate ?? DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setStateDialog(() => tempDate = picked);
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setStateDialog(() {
                      tempPriority = null;
                      tempDate = null;
                    });
                  },
                  child: const Text('Limpar'),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _filterPriority = tempPriority;
                      _filterDate = tempDate;
                      _applyFilters();
                    });
                    Navigator.pop(ctx);
                  },
                  child: const Text('Aplicar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Color _priorityColor(int priority) {
    switch (priority) {
      case 3:
        return Colors.red;
      case 2:
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  String _priorityLabel(int priority) {
    switch (priority) {
      case 3:
        return 'Alta';
      case 2:
        return 'Média';
      default:
        return 'Baixa';
    }
  }

  String _formatDateTime(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final hh = d.hour.toString().padLeft(2, '0');
    final min = d.minute.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year} às $hh:$min';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_showCompleted ? 'Tarefas Concluídas' : 'Minhas Tarefas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            tooltip: 'Filtros',
            onPressed: _openFilterDialog,
          ),
          IconButton(
            icon: Icon(_showCompleted ? Icons.list_alt : Icons.check_circle),
            tooltip: _showCompleted ? 'Ver pendentes' : 'Ver concluídas',
            onPressed: () {
              setState(() {
                _showCompleted = !_showCompleted;
                _applyFilters();
              });
            },
          ),
        ],
      ),
      body: _visibleTasks.isEmpty
          ? const Center(child: Text('Nenhuma tarefa encontrada'))
          : ListView.builder(
              itemCount: _visibleTasks.length,
              itemBuilder: (ctx, index) {
                final task = _visibleTasks[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    leading: Checkbox(
                      value: task.isCompleted,
                      onChanged: (_) => _toggleCompleted(task),
                    ),
                    title: Text(
                      task.description,
                      style: TextStyle(
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    subtitle: Row(
                      children: [
                        Icon(
                          Icons.circle,
                          size: 10,
                          color: _priorityColor(task.priority),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${_formatDateTime(task.dateTime)} • ${_priorityLabel(task.priority)}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteTask(task),
                    ),
                    onTap: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TaskFormPage(task: task),
                        ),
                      );
                      if (result == true) _loadTasks();
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TaskFormPage()),
          );
          if (result == true) _loadTasks();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
