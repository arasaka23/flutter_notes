import 'package:flutter_bloc/flutter_bloc.dart';

class NotesCubit extends Cubit<List<String>> {
  NotesCubit() : super([]);

  void addNote(String text) {
    if (text.trim().isEmpty) return;
    emit([...state, text.trim()]);
  }

  void deleteNote(int index) {
    final newState = List<String>.from(state);
    newState.removeAt(index);
    emit(newState);
  }

  void updateNote(int index, String newText) {
    if (newText.trim().isEmpty) return;
    final newState = List<String>.from(state);
    newState[index] = newText.trim();
    emit(newState);
  }
}