import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/notes_cubit.dart';
import '../models/note.dart';

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Просмотр полного текста (одинарный клик)
  void _viewNote(BuildContext context, Note note) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            if (note.isImportant)
              const Icon(Icons.star, color: Colors.amber)
            else
              const Icon(Icons.notes),
            const SizedBox(width: 8),
            const Text('Заметка'),
          ],
        ),
        content: SingleChildScrollView(child: Text(note.text)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  // Редактирование (долгое нажатие)
  void _editNote(BuildContext context, int index, String oldText) {
    final editController = TextEditingController(text: oldText);
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Редактировать заметку'),
        content: TextField(
          controller: editController,
          maxLines: 3,
          autofocus: true,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<NotesCubit>().updateNote(index, editController.text);
              Navigator.pop(dialogContext);
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Заметки')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              maxLines: 3,
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                context.read<NotesCubit>().addNote(_controller.text);
                _controller.clear();
              },
              child: const Text('Сохранить'),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: BlocBuilder<NotesCubit, List<Note>>(
                builder: (context, notes) {
                  if (notes.isEmpty) {
                    return const Center(child: Text('Пусто'));
                  }
                  return ListView.builder(
                    itemCount: notes.length,
                    itemBuilder: (context, index) {
                      final note = notes[index];
                      return Dismissible(
                        key: ValueKey('note_$index'),
                        // Свайп вправо - зеленый фон (снять важность)
                        background: Container(
                          color: Colors.green,
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: const Icon(Icons.star_border, color: Colors.white),
                        ),
                        // Свайп влево - красный фон (удалить)
                        secondaryBackground: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        confirmDismiss: (direction) async {
                          if (direction == DismissDirection.endToStart) {
                            // Свайп влево -> удаляем
                            context.read<NotesCubit>().deleteNote(index);
                            return false;
                          } else {
                            // Свайп вправо -> снимаем статус важного
                            context.read<NotesCubit>().clearImportant(index);
                            return false;
                          }
                        },
                        child: GestureDetector(
                          // Двойное нажатие - меняем статус
                          onDoubleTap: () =>
                              context.read<NotesCubit>().toggleImportant(index),
                          child: Card(
                            color: note.isImportant ? Colors.amber.shade100 : null,
                            child: ListTile(
                              leading: note.isImportant
                                  ? const Icon(Icons.star, color: Colors.amber)
                                  : null,
                              title: Text(
                                note.text,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: note.isImportant
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                              onTap: () => _viewNote(context, note),
                              onLongPress: () =>
                                  _editNote(context, index, note.text),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}