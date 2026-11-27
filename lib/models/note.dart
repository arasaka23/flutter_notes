class Note {
  final String text;
  final bool isImportant;

  const Note({required this.text, this.isImportant = false});

  Note copyWith({String? text, bool? isImportant}) {
    return Note(
      text: text ?? this.text,
      isImportant: isImportant ?? this.isImportant,
    );
  }
}