import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/note.dart';

class NotesCubit extends Cubit<List<Note>> {
  NotesCubit() : super([]);

  void addNote(String text) {
    if (text.trim().isEmpty) return;
    emit([...state, Note(text: text.trim())]);
  }

  void deleteNote(int index) {
    final newState = List<Note>.from(state)..removeAt(index);
    emit(newState);
  }

  void updateNote(int index, String newText) {
    if (newText.trim().isEmpty) return;
    final newState = List<Note>.from(state);
    newState[index] = newState[index].copyWith(text: newText.trim());
    emit(newState);
  }

  void toggleImportant(int index) {
    final newState = List<Note>.from(state);
    final note = newState[index];
    newState[index] = note.copyWith(isImportant: !note.isImportant);
    emit(newState);
  }

  void clearImportant(int index) {
    final newState = List<Note>.from(state);
    final note = newState[index];
    if (!note.isImportant) return;
    newState[index] = note.copyWith(isImportant: false);
    emit(newState);
  }
}